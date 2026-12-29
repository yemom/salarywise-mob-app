
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salarywise_ai/app/router/app_router.dart';
import 'package:salarywise_ai/app/theme/app_theme.dart';
import 'package:salarywise_ai/core/ai/local_financial_engine.dart';
import 'package:salarywise_ai/core/analysis/analysis_runner_core.dart';
import 'package:salarywise_ai/core/background/background_service.dart';
import 'package:salarywise_ai/core/notifications/local_notification_engine.dart';
import 'package:salarywise_ai/core/notifications/push_notification_service.dart';
import 'package:salarywise_ai/core/providers/core_providers.dart';
import 'package:salarywise_ai/core/services/connectivity_service.dart';
import 'package:salarywise_ai/core/services/database_service.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';
import 'package:salarywise_ai/core/security/pin_service.dart';
import 'package:salarywise_ai/features/auth/providers/auth_providers.dart';
import 'package:salarywise_ai/features/auth/session_controller.dart';
import 'package:salarywise_ai/features/sms_integration/sms_integration_service.dart';

/// Root application widget.
class SalaryWiseApp extends ConsumerStatefulWidget {
  const SalaryWiseApp({super.key});

  @override
  ConsumerState<SalaryWiseApp> createState() => _SalaryWiseAppState();
}

class _SalaryWiseAppState extends ConsumerState<SalaryWiseApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initialize SMS integration listener and run startup permission/sync check.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(appLockProvider.notifier).load());
      unawaited(ref.read(smsIntegrationServiceProvider).runStartupSyncIfPermitted());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      try {
        ref.read(appLockProvider.notifier).handleAppPaused();
      } catch (_) {}
    } else if (state == AppLifecycleState.resumed) {
      try {
        final shouldLock = ref.read(appLockProvider.notifier).handleAppResumed();
        if (shouldLock) {
          ref.read(sessionProvider.notifier).lock();
        }
      } catch (_) {}
      // Recover SMS messages persisted while app was backgrounded/terminated
      // and detect any permission changes made in Android Settings.
      try {
        unawaited(
          ref.read(smsIntegrationServiceProvider).runStartupSyncIfPermitted(),
        );
      } catch (_) {}
    }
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
  try {
    await NotificationService().requestPermissions();
  } catch (_) {
    // Permission prompt is best-effort; app remains usable offline.
  }
  await ConnectivityService().init();
  await PinService().hasPin(); // warm up storage
  try {
    await PushNotificationService().init();
  } catch (_) {
    // Firebase/FCM is optional and must never block offline startup.
  }
  await BackgroundService().init();
  await BackgroundService().schedulePeriodicAnalysis();

  // Offline-first recovery: if a scheduled 10-day analysis was missed while the
  // app was closed, run it on open. This never requires backend connectivity.
  try {
    final db = DatabaseService().database;
    final settingsRows = await db.getAllSettings();
    final settings = settingsRows.isEmpty ? null : settingsRows.first;
    await AnalysisRunnerCore.runIfDue(
      db: db,
      engine: const LocalFinancialEngine(),
      notificationEngine: LocalNotificationEngine(db, NotificationService()),
      warningThreshold: settings?.warningThreshold ?? 70,
      criticalThreshold: settings?.criticalThreshold ?? 95,
      notificationsEnabled: settings?.notificationEnabled ?? true,
    );
  } catch (_) {
    // Analysis recovery is best-effort and must not block app startup.
  }
}
