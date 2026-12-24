
import 'package:dio/dio.dart';

import '../services/secure_storage_service.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Central REST client for the SalaryWise backend.
///
/// - Attaches the JWT automatically from secure storage.
/// - Transparently refreshes an expired token once and retries.
/// - Supports idempotency keys for financial write requests.
/// - Maps Dio errors to [ApiException] with readable messages.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: 'application/json',
        headers: {'Accept': 'application/json'},
        // Let the interceptor decide about 401 so refresh can happen first.
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService().getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) async {
          // Attempt refresh + retry on 401 (once).
          if (response.statusCode == 401 &&
              response.requestOptions.extra['retried'] != true) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final requestOptions = response.requestOptions
                ..extra['retried'] = true;
              final token = await SecureStorageService().getAccessToken();
              requestOptions.headers['Authorization'] = 'Bearer $token';
              try {
                final retryResponse = await _dio.fetch(requestOptions);
                return handler.resolve(retryResponse);
              } catch (_) {
                // fall through to original 401
              }
            }
          }
          handler.next(response);
        },
      ),
    );
  }

  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  late final Dio _dio;

  Dio get dio => _dio;

  Future<bool> _tryRefresh() async {
    final refreshToken = await SecureStorageService().getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final response = await _dio.post(
        ApiConfig.refreshPath,
        queryParameters: {'refreshToken': refreshToken},
        options: Options(extra: {'retried': true}),
      );
      final data = response.data;
      if (data is Map && data['success'] == true) {
        final payload = data['data'] as Map?;
        final newToken = payload?['token'] as String?;
        final newRefresh = payload?['refreshToken'] as String? ?? refreshToken;
        if (newToken != null) {
          await SecureStorageService()
              .saveTokens(accessToken: newToken, refreshToken: newRefresh);
          return true;
        }
      }
    } catch (_) {
      // Refresh failed - user must log in again.
    }
    await SecureStorageService().clearTokens();
    return false;
  }

  /// Perform a GET request and return the `data` field of the API envelope.
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final response = await _request(() => _dio.get(path, queryParameters: query));
    return _unwrap(response);
  }

  /// Perform a POST request. [idempotencyKey] prevents duplicate writes.
  Future<dynamic> post(String path,
      {Object? body, String? idempotencyKey}) async {
    final response = await _request(() => _dio.post(
          path,
          data: body,
          options: Options(headers: {
            if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey,
          }),
        ));
    return _unwrap(response);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final response = await _request(() => _dio.put(path, data: body));
    return _unwrap(response);
  }

  Future<dynamic> delete(String path, {Object? body}) async {
    final response = await _request(() => _dio.delete(path, data: body));
    return _unwrap(response);
  }

  Future<Response<dynamic>> _request(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) {
        return response;
      }
      throw _mapError(response);
    } on DioException catch (e) {
      if (e.response != null) {
        throw _mapError(e.response!);
      }
      throw const ApiException(
        'Cannot reach the server. Your data is saved locally and will sync when online.',
      );
    }
  }

  dynamic _unwrap(Response<dynamic> response) {
    final data = response.data;
    if (data is Map && data.containsKey('success')) {
      if (data['success'] == true) {
        return data['data'];
      }
      throw ApiException(
        (data['message'] as String?) ?? 'Request failed',
        statusCode: response.statusCode,
      );
    }
    return data;
  }

  ApiException _mapError(Response<dynamic> response) {
    final data = response.data;
    String message = 'Request failed (${response.statusCode})';
    String? errorCode;
    if (data is Map) {
      final raw = data['message'];
      if (raw is String && raw.isNotEmpty) {
        message = raw;
        final match = RegExp(r'\[(\w+)\]').firstMatch(raw);
        errorCode = match?.group(1);
      }
    }
    return ApiException(message, statusCode: response.statusCode, errorCode: errorCode);
  }
}
