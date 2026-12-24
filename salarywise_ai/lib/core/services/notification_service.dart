import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:salarywise_ai/core/constants/app_constants.dart';

/// Abstraction over the notification presenter so the decision engine can be
/// tested without platform channels.
abstract class NotificationPresenter {
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String channelId,
  });
}

/// Wrapper around flutter_local_notifications.
///
/// Handles Android notification channels, permission requests, and showing
/// immediate notifications. Duplicate-notification suppression is handled by
/// the database layer (see [SalaryWiseDatabase.hasRecentDuplicateNotification]).
class NotificationService implements NotificationPresenter {
  NotificationService._internal();

  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Initialize the notification plugin and Android notification channels.
  Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _configureAndroidChannels();
    _initialized = true;
  }

  Future<void> _configureAndroidChannels() async {
    final android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.channelGeneral,
        'General Notifications',
        description: 'General app notifications',
        importance: Importance.defaultImportance,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.channelAlerts,
        'Financial Alerts',
        description: 'Salary depletion and spending alerts',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.channelCriticalAlerts,
        'Critical Financial Alerts',
        description: 'Urgent alerts when remaining spendable income drops to 10% or below',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 500, 250, 500, 250, 800]),
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.channelAnalysis,
        'Financial Analysis',
        description: '10-day automated analysis results',
        importance: Importance.defaultImportance,
      ),
    );
  }

  /// Request notification permissions (required on Android 13+ / iOS).
  Future<bool> requestPermissions() async {
    final android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission();
    return granted == true;
  }

  /// Show an immediate notification.
  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String channelId = AppConstants.channelGeneral,
  }) async {
    final androidDetails = _channelDetails(channelId);
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }

  AndroidNotificationDetails _channelDetails(String channelId) {
    switch (channelId) {
      case AppConstants.channelCriticalAlerts:
        return AndroidNotificationDetails(
          AppConstants.channelCriticalAlerts,
          'Critical Financial Alerts',
          channelDescription:
              'Urgent alerts when remaining spendable income drops to 10% or below',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 250, 500, 250, 800]),
        );
      case AppConstants.channelAlerts:
        return const AndroidNotificationDetails(
          AppConstants.channelAlerts,
          'Financial Alerts',
          channelDescription: 'Salary depletion and spending alerts',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        );
      case AppConstants.channelAnalysis:
        return const AndroidNotificationDetails(
          AppConstants.channelAnalysis,
          'Financial Analysis',
          channelDescription: '10-day automated analysis results',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
      case AppConstants.channelGeneral:
      default:
        return const AndroidNotificationDetails(
          AppConstants.channelGeneral,
          'General',
          channelDescription: 'General app notifications',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
    }
  }

  /// Cancel a specific notification by ID.
  Future<void> cancel(int id) async => _plugin.cancel(id);

  /// Cancel all notifications.
  Future<void> cancelAll() async => _plugin.cancelAll();

  /// Optional callback invoked when the user taps a local notification.
  static void Function(String? payload)? onNotificationTapped;

  void _onNotificationTapped(NotificationResponse details) {
    onNotificationTapped?.call(details.payload);
  }
}
