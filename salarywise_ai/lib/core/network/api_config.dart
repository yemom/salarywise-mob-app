
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Configuration for the SalaryWise backend REST API.
class ApiConfig {
  ApiConfig._();

  /// Default API base URL.
  ///
  /// Android emulators reach the host machine at 10.0.2.2; desktop and iOS
  /// simulators use localhost. Override at runtime with [overrideBaseUrl].
  static String? overrideBaseUrl;

  static String get baseUrl {
    if (overrideBaseUrl != null && overrideBaseUrl!.isNotEmpty) {
      return overrideBaseUrl!;
    }
    if (kIsWeb) return 'http://localhost:8080/api/v1';
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8080/api/v1';
    return 'http://localhost:8080/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String loginPath = '/auth/login';
  static const String registerPath = '/auth/register';
  static const String refreshPath = '/auth/refresh';
  static const String mePath = '/users/me';
  static const String incomePath = '/income';
  static const String expensesPath = '/expenses';
  static const String savingsPath = '/savings';
  static const String budgetsPath = '/budgets';
  static const String dashboardSummaryPath = '/dashboard/summary';
  static const String aiChatPath = '/ai/chat';
  static const String aiForecastPath = '/ai/forecast';
  static const String syncPushPath = '/sync/push';
  static const String syncPullPath = '/sync/pull';
  static const String notificationsPath = '/notifications';
  static const String registerDevicePath = '/notifications/register-device';
}
