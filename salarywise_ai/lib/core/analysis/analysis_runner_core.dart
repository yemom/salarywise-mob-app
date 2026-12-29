
import 'package:drift/drift.dart' show Value;

import '../ai/local_financial_engine.dart';
import '../database/salarywise_database.dart';
import '../notifications/local_notification_engine.dart';
import 'financial_context_assembler.dart';

/// Platform-independent 10-day analysis pipeline.
///
/// Shared by the app (foreground) and the Workmanager background isolate so
/// both paths use identical eligibility and intelligence rules.
class AnalysisRunnerCore {
  AnalysisRunnerCore._();

  /// Runs an analysis when 10 days have elapsed since the last one (or when
  /// [force] is true, or [intervalDays] is overridden per user settings).
  ///
  /// Returns the analysis summary when it ran, otherwise null.
  static Future<String?> runIfDue({
    required SalaryWiseDatabase db,
    required LocalFinancialEngine engine,
    required LocalNotificationEngine notificationEngine,
    bool force = false,
    int intervalDays = 10,
    int warningThreshold = 70,
    int criticalThreshold = 95,
    bool notificationsEnabled = true,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final latest = await db.getLatestFinancialAnalysis();
    final due = latest == null ||
        currentTime.difference(latest.analysisDate).inDays >= intervalDays;
    if (!force && !due) return null;

    final latestTxAt = await db.getLatestTransactionTimestamp();
    if (!force &&
        latest != null &&
        latestTxAt != null &&
        latest.lastAnalyzedTransactionAt != null &&
        !latestTxAt.isAfter(latest.lastAnalyzedTransactionAt!)) {
      return null;
    }

    final context = await FinancialContextAssembler.fromDatabase(
      db,
      now: currentTime,
    );
    final analysis = engine.analyze(context);

    final periodStart = currentTime.subtract(Duration(days: intervalDays - 1));
    await db.insertFinancialAnalysis(FinancialAnalysisCompanion.insert(
      periodStart:
          DateTime(periodStart.year, periodStart.month, periodStart.day),
      periodEnd: DateTime(currentTime.year, currentTime.month, currentTime.day),
      totalIncome: analysis.snapshot.totalIncomeMinor,
      totalExpenses: analysis.snapshot.totalExpensesMinor,
      availableBalance: analysis.snapshot.availableBalanceMinor,
      averageDailySpending: analysis.forecast.averageDailySpendingMinor,
      predictedExpenses: analysis.forecast.predictedRemainingExpensesMinor,
      predictedEndBalance: analysis.forecast.projectedEndBalanceMinor,
      predictedDepletionDate: Value(analysis.forecast.predictedDepletionDate),
      financialRiskLevel: analysis.riskLevel.name,
      analysisSummary: Value(analysis.summary),
      lastAnalyzedTransactionAt: Value(latestTxAt ?? currentTime),
      analysisVersion: const Value(1),
      nextScheduledAnalysisAt: Value(currentTime.add(Duration(days: intervalDays))),
    ));

    await notificationEngine.evaluate(
      analysis: analysis,
      context: context,
      warningThreshold: warningThreshold,
      criticalThreshold: criticalThreshold,
      notificationsEnabled: notificationsEnabled,
    );
    await notificationEngine.notifyAnalysisComplete(
      analysis.summary,
      notificationsEnabled: notificationsEnabled,
    );
    return analysis.summary;
  }
}
