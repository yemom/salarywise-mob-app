import 'dart:async';

import 'package:flutter/services.dart';

/// Thin wrapper over the platform channels used by the native SMS integration.
///
/// MethodChannel:  com.salarywise.sms_integration
/// EventChannel:   com.salarywise.sms_integration/sms_stream
class SmsNativeService {
  SmsNativeService._internal();
  static final SmsNativeService instance = SmsNativeService._internal();

  static const _methodChannel = MethodChannel('com.salarywise.sms_integration');
  static const _eventChannel =
      EventChannel('com.salarywise.sms_integration/sms_stream');

  /// Stream of raw incoming SMS messages from the native receiver.
  Stream<Map<String, dynamic>?> get smsStream =>
      _eventChannel.receiveBroadcastStream().map((e) {
        if (e is Map) return Map<String, dynamic>.from(e);
        return null;
      });

  Future<Map<String, dynamic>> getPermissionStatus() async {
    try {
      final result = await _methodChannel.invokeMethod('getPermissionStatus');
      if (result is Map) return Map<String, dynamic>.from(result);
      return {'granted': false, 'status': 'unavailable'};
    } on PlatformException {
      return {'granted': false, 'status': 'unavailable'};
    } on MissingPluginException {
      return {'granted': false, 'status': 'unsupported'};
    }
  }

  /// Whether SMS/RECEIVE permission is granted (legacy convenience).
  Future<bool> checkPermission() async {
    final status = await getPermissionStatus();
    return status['granted'] == true;
  }

  /// Request RECEIVE_SMS runtime permission from the user.
  /// Returns the actual permission result map from Android.
  Future<Map<String, dynamic>> requestPermission() async {
    try {
      final result = await _methodChannel.invokeMethod('requestPermission');
      if (result is Map) return Map<String, dynamic>.from(result);
      if (result == true) return {'granted': true, 'status': 'granted'};
      return await getPermissionStatus();
    } on PlatformException {
      return await getPermissionStatus();
    } on MissingPluginException {
      return {'granted': false, 'status': 'unsupported'};
    }
  }

  /// Request READ_SMS runtime permission separately when user chooses inbox scan.
  Future<Map<String, dynamic>> requestReadInboxPermission() async {
    try {
      final result =
          await _methodChannel.invokeMethod('requestReadInboxPermission');
      if (result is Map) return Map<String, dynamic>.from(result);
      return await getPermissionStatus();
    } on PlatformException {
      return await getPermissionStatus();
    } on MissingPluginException {
      return {'granted': false, 'status': 'unsupported'};
    }
  }

  /// Request POST_NOTIFICATIONS permission on Android 13+.
  Future<Map<String, dynamic>> requestNotificationPermission() async {
    try {
      final result =
          await _methodChannel.invokeMethod('requestNotificationPermission');
      if (result is Map) return Map<String, dynamic>.from(result);
      return await getPermissionStatus();
    } on PlatformException {
      return await getPermissionStatus();
    } on MissingPluginException {
      return {'granted': true, 'status': 'unsupported'};
    }
  }

  Future<bool> isSmsEnabled() async {
    try {
      final result = await _methodChannel.invokeMethod('isSmsEnabled');
      return result == true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> setSmsEnabled(bool enabled) async {
    try {
      await _methodChannel.invokeMethod('setSmsEnabled', {'enabled': enabled});
    } catch (_) {}
  }

  Future<bool> openAppSettings() async {
    try {
      final result = await _methodChannel.invokeMethod('openAppSettings');
      return result == true;
    } on PlatformException {
      return false;
    }
  }

  /// Drain SMS messages persisted natively while Flutter was unavailable.
  /// Items are NOT deleted until ackSms/ackSmsKeys is called after DB persistence.
  Future<List<Map<String, dynamic>>> drainPendingSms() async {
    try {
      final result = await _methodChannel.invokeMethod('drainPendingSms');
      if (result is List) {
        return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return const [];
    } catch (_) {
      return const [];
    }
  }

  Future<void> ackSms(String key) async {
    if (key.isEmpty) return;
    try {
      await _methodChannel.invokeMethod('ackSms', {'key': key});
    } catch (_) {}
  }

  Future<void> ackSmsKeys(List<String> keys) async {
    if (keys.isEmpty) return;
    try {
      await _methodChannel.invokeMethod('ackSms', {'keys': keys});
    } catch (_) {}
  }

  /// Read existing inbox SMS messages (requires READ_SMS permission).
  Future<List<Map<String, dynamic>>> readInbox({
    int limit = 300,
    DateTime? since,
    bool ascending = false,
  }) async {
    try {
      final result = await _methodChannel.invokeMethod('readInbox', {
        'limit': limit,
        'sinceMs': since?.millisecondsSinceEpoch ?? 0,
        'ascending': ascending,
      });
      if (result is List) {
        return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return const [];
    } catch (_) {
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> getSupportedProviders() async {
    try {
      final result = await _methodChannel.invokeMethod('getSupportedProviders');
      if (result is List) {
        return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return <Map<String, dynamic>>[];
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }
}
