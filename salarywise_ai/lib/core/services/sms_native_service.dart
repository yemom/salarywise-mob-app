import 'dart:async';

import 'package:flutter/services.dart';

/// Thin wrapper over the platform channels used by the native SMS integration.
///
/// MethodChannel:  com.salarywise.sms_integration
///   - checkPermission     -> bool
///   - requestPermission   -> bool
///   - isSmsEnabled        -> bool
///   - setSmsEnabled       -> bool (arg: enabled)
///   - getSupportedProviders -> List<Map>
///
/// EventChannel:   com.salarywise.sms_integration/sms_stream
///   Emits:          { sender: String, body: String, timestamp: int }
class SmsNativeService {
  SmsNativeService._internal();
  static final SmsNativeService instance = SmsNativeService._internal();

  static const _methodChannel = MethodChannel('com.salarywise.sms_integration');
  static const _eventChannel =
      EventChannel('com.salarywise.sms_integration/sms_stream');

  /// Stream of raw incoming SMS messages from the native receiver.
  Stream<Map<String, dynamic>?> get smsStream =>
      _eventChannel.receiveBroadcastStream().cast<Map<String, dynamic>?>();

  /// Whether the RECEIVE_SMS permission is granted.
  Future<bool> checkPermission() async {
    try {
      final result = await _methodChannel.invokeMethod('checkPermission');
      return result == true;
    } on PlatformException {
      return false;
    }
  }

  /// Request the RECEIVE_SMS runtime permission from the user.
  Future<bool> requestPermission() async {
    try {
      final result = await _methodChannel.invokeMethod('requestPermission');
      return result == true;
    } on PlatformException {
      return false;
    }
  }

  /// Whether the user has enabled SMS integration (stored consent).
  Future<bool> isSmsEnabled() async {
    try {
      final result = await _methodChannel.invokeMethod('isSmsEnabled');
      return result == true;
    } on PlatformException {
      return false;
    }
  }

  /// Persist the user's SMS integration consent.
  Future<void> setSmsEnabled(bool enabled) async {
    await _methodChannel.invokeMethod('setSmsEnabled', {'enabled': enabled});
  }

  /// List of supported providers and whether each is enabled.
  Future<List<Map<String, dynamic>>> getSupportedProviders() async {
    final result = await _methodChannel.invokeMethod('getSupportedProviders');
    if (result is List) {
      return result.cast<Map<String, dynamic>>();
    }
    return <Map<String, dynamic>>[];
  }
}
