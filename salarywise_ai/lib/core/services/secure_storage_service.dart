

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure, encrypted key-value storage for sensitive configuration.
class SecureStorageService {
  SecureStorageService._internal() : _storage = const FlutterSecureStorage();

  /// In-memory test constructor (avoids platform channel calls in unit tests).
  SecureStorageService.forTesting() : _storage = _InMemoryFlutterSecureStorage();

  static final SecureStorageService _instance = SecureStorageService._internal();

  factory SecureStorageService() => _instance;

  final FlutterSecureStorage _storage;

  // Keys
  static const String _pinHashKey = 'salarywise_pin_hash';
  static const String _biometricEnabledKey = 'salarywise_biometric_enabled';
  static const String _onboardingCompleteKey = 'salarywise_onboarding_complete';
  static const String _accessTokenKey = 'salarywise_access_token';
  static const String _refreshTokenKey = 'salarywise_refresh_token';
  static const String _lastSyncAtKey = 'salarywise_last_sync_at';
  static const String _apiBaseUrlKey = 'salarywise_api_base_url';
  static const String _autoLockTimeoutKey = 'salarywise_auto_lock_timeout_sec';
  static const String _lastAuthAtKey = 'salarywise_last_auth_at';

  /// Store the PIN hash.
  Future<void> setPinHash(String hash) async {
    await _storage.write(key: _pinHashKey, value: hash);
  }

  /// Retrieve the stored PIN hash, if any.
  Future<String?> getPinHash() async => _storage.read(key: _pinHashKey);

  /// Remove the PIN hash.
  Future<void> removePinHash() async => _storage.delete(key: _pinHashKey);

  /// Whether biometric authentication is enabled.
  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _biometricEnabledKey, value: enabled.toString());
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  /// Whether onboarding has been completed.
  Future<void> setOnboardingComplete(bool complete) async {
    await _storage.write(
        key: _onboardingCompleteKey, value: complete.toString());
  }

  Future<bool> isOnboardingComplete() async {
    final value = await _storage.read(key: _onboardingCompleteKey);
    return value == 'true';
  }

  // ---------------------------------------------------------------------------
  // Authentication tokens
  // ---------------------------------------------------------------------------
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> getAccessToken() async => _storage.read(key: _accessTokenKey);

  Future<String?> getRefreshToken() async => _storage.read(key: _refreshTokenKey);

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  // ---------------------------------------------------------------------------
  // Synchronization metadata
  // ---------------------------------------------------------------------------
  Future<void> setLastSyncAt(DateTime dateTime) async {
    await _storage.write(key: _lastSyncAtKey, value: dateTime.toIso8601String());
  }

  Future<DateTime?> getLastSyncAt() async {
    final raw = await _storage.read(key: _lastSyncAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  /// Optional custom backend URL (defaults to the platform default).
  Future<void> setApiBaseUrl(String url) async {
    await _storage.write(key: _apiBaseUrlKey, value: url);
  }

  Future<String?> getApiBaseUrl() async => _storage.read(key: _apiBaseUrlKey);

  /// Auto-lock timeout in seconds (0 = immediately, 30, 60, 300). Default 60s.
  Future<void> setAutoLockTimeoutSeconds(int seconds) async {
    await _storage.write(key: _autoLockTimeoutKey, value: seconds.toString());
  }

  Future<int> getAutoLockTimeoutSeconds() async {
    final raw = await _storage.read(key: _autoLockTimeoutKey);
    return int.tryParse(raw ?? '') ?? 60;
  }

  /// Timestamp of last successful authentication (biometric or PIN).
  Future<void> setLastAuthAt(DateTime dt) async {
    await _storage.write(key: _lastAuthAtKey, value: dt.toIso8601String());
  }

  Future<DateTime?> getLastAuthAt() async {
    final raw = await _storage.read(key: _lastAuthAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  /// Clear all secure storage (used on data deletion).
  Future<void> clearAll() async => _storage.deleteAll();
}

class _InMemoryFlutterSecureStorage extends FlutterSecureStorage {
  final Map<String, String> _map = {};

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _map.remove(key);
    } else {
      _map[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _map[key];

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _map.remove(key);
  }

  @override
  Future<void> deleteAll({
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _map.clear();
  }
}
