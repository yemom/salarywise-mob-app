
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salarywise_ai/app/router/app_router.dart';
import 'package:salarywise_ai/app/theme/app_theme.dart';
import 'package:salarywise_ai/core/background/background_service.dart';
import 'package:salarywise_ai/core/notifications/push_notification_service.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/core/services/connectivity_service.dart';
import 'package:salarywise_ai/core/services/database_service.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';
import 'package:salarywise_ai/core/security/pin_service.dart';
import 'package:salarywise_ai/features/sms_integration/sms_integration_service.dart';

/// Root application widget.
class SalaryWiseApp extends ConsumerStatefulWidget {
  const SalaryWiseApp({super.key});

  @override
  ConsumerState<SalaryWiseApp> createState() => _SalaryWiseAppState();
}

class _SalaryWiseAppState extends ConsumerState<SalaryWiseApp> {
  @override
  void initState() {
    super.initState();
    // Initialize SMS integration listener (no-op if disabled or unsupported).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(smsIntegrationServiceProvider);
      ref.read(smsIntegrationNotifierProvider.notifier).refreshStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'SalaryWise AI',
      debugShowCheckedModeBanner: false,
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

/// Initializes core services before the app runs.
Future<void> initializeServices() async {
  await DatabaseService().init();
  await NotificationService().init();
  await NotificationService().requestPermissions();
  await ConnectivityService().init();
  await PinService().hasPin(); // warm up storage
  await PushNotificationService().init();
  await BackgroundService().init();
  await BackgroundService().schedulePeriodicAnalysis();
}
