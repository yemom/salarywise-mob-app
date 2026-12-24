
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../network/api_config.dart';
import '../services/notification_service.dart';
import '../constants/app_constants.dart';

/// Background FCM handler - must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase not configured - ignore.
  }
}

/// Firebase Cloud Messaging integration.
///
/// Degrades gracefully when Firebase is not configured: the app still works and
/// local notifications continue to function.
class PushNotificationService {
  PushNotificationService._internal();

  static final PushNotificationService _instance = PushNotificationService._internal();

  factory PushNotificationService() => _instance;

  bool _initialized = false;
  String? _token;

  bool get isInitialized => _initialized;
  String? get token => _token;

  /// Initialize Firebase Messaging. Safe to call multiple times.
  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      // FCM push is mobile-only; desktop relies on local notifications.
      return;
    }
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      _token = await messaging.getToken();

      messaging.onTokenRefresh.listen((newToken) {
        _token = newToken;
        registerTokenWithBackend();
      });

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      _initialized = true;
    } catch (e) {
      debugPrint('Push notifications unavailable: $e');
      _initialized = false;
    }
  }

  /// Send the current FCM token to the backend so it can deliver pushes.
  Future<bool> registerTokenWithBackend() async {
    if (!_initialized || _token == null) return false;
    try {
      await ApiClient().post(
        ApiConfig.registerDevicePath,
        body: {
          'fcmToken': _token,
          'deviceType': Platform.isAndroid ? 'android' : 'ios',
        },
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    final priority = message.data['priority']?.toString().toUpperCase();
    final channelId = message.data['channelId']?.toString() ??
        (priority == 'CRITICAL'
            ? AppConstants.channelCriticalAlerts
            : AppConstants.channelAlerts);
    await NotificationService().show(
      id: message.messageId.hashCode,
      title: notification.title ?? 'SalaryWise AI',
      body: notification.body ?? '',
      channelId: channelId,
    );
  }
}
