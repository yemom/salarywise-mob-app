
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../ai/local_financial_engine.dart';
import '../analysis/analysis_runner_core.dart';
import '../constants/app_constants.dart';
import '../database/salarywise_database.dart';
import '../notifications/local_notification_engine.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

/// Top-level dispatcher required by Workmanager. Runs in an isolate without
/// access to the app's providers, so it opens the database itself and reuses
/// the same [AnalysisRunnerCore] pipeline as the foreground app.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      switch (task) {
        case AppConstants.backgroundAnalysisTask:
          await BackgroundTasks.runPeriodicAnalysis();
          return true;
        case AppConstants.immediateRecalcTask:
          await BackgroundTasks.runPeriodicAnalysis(force: true);
          return true;
        default:
          return true;
      }
    } catch (e) {
      debugPrint('Background task $task failed: $e');
      return false;
    }
  });
}

/// Background task implementations.
///
/// The 10-day eligibility is decided from the stored last-analysis timestamp
/// (a fixed calendar schedule cannot represent a rolling 10-day interval).
class BackgroundTasks {
  BackgroundTasks._();

  /// Whether a new 10-day analysis is due.
  static bool isAnalysisDue(DateTime? lastAnalysisAt, DateTime now, {int intervalDays = 10}) {
    if (lastAnalysisAt == null) return true;
    return now.difference(lastAnalysisAt).inDays >= intervalDays;
  }

  /// Runs the real financial analysis inside the background isolate.
  static Future<void> runPeriodicAnalysis({bool force = false}) async {
    await DatabaseService().init();
    await NotificationService().init();
    final SalaryWiseDatabase db = DatabaseService().database;
    final settingsRows = await db.getAllSettings();
    final settings = settingsRows.isEmpty ? null : settingsRows.first;

    await AnalysisRunnerCore.runIfDue(
      db: db,
      engine: const LocalFinancialEngine(),
      notificationEngine: LocalNotificationEngine(db, NotificationService()),
      force: force,
      warningThreshold: settings?.warningThreshold ?? 70,
      criticalThreshold: settings?.criticalThreshold ?? 95,
      notificationsEnabled: settings?.notificationEnabled ?? true,
    );
  }

  static Future<void> runQuickRecalculation() => runPeriodicAnalysis(force: true);
}

/// Registers periodic background work with Workmanager.
class BackgroundService {
  BackgroundService._internal();

  static final BackgroundService _instance = BackgroundService._internal();

  factory BackgroundService() => _instance;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await Workmanager().initialize(callbackDispatcher);
      _initialized = true;
    } catch (e) {
      debugPrint('Workmanager unavailable: $e');
    }
  }

  /// Schedule the periodic financial analysis check (runs daily; the actual
  /// 10-day eligibility is evaluated from the stored timestamp).
  Future<void> schedulePeriodicAnalysis() async {
    if (!_initialized) return;
    await Workmanager().registerPeriodicTask(
      'salarywise-periodic-analysis',
      AppConstants.backgroundAnalysisTask,
      frequency: const Duration(hours: 24),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await Workmanager().cancelAll();
  }
}
