import 'dart:convert';

import '../ai/local_financial_engine.dart';
import '../ai/models.dart';
import '../constants/app_constants.dart';
import '../database/salarywise_database.dart';
import '../services/notification_service.dart';

/// A notification produced by the local decision engine.
class LocalAlert {
  final String title;
  final String message;
  final String type;
  final String priority;
  final String channelId;

  const LocalAlert({
    required this.title,
    required this.message,
    required this.type,
    required this.priority,
    required this.channelId,
  });
}

/// On-device financial notification decision engine.
///
/// Mirrors the backend rules so critical alerts keep working offline:
/// 10% critical remaining income alert (with recovery), spending thresholds,
/// depletion risk, anomalies, savings progress and positive feedback.
class LocalNotificationEngine {
  LocalNotificationEngine(this._db, this._notificationService);

  final SalaryWiseDatabase _db;
  final NotificationPresenter _notificationService;

  static const int _thresholdCooldownMinutes = 720; // 12 hours
  static const int _anomalyCooldownMinutes = 60;

  /// Evaluate all local rules and emit notifications. Returns generated alerts.
  Future<List<LocalAlert>> evaluate({
    required FinancialAnalysisResult analysis,
    required FinancialContext context,
    int warningThreshold = 70,
    int criticalThreshold = 95,
    bool notificationsEnabled = true,
  }) async {
    if (!notificationsEnabled) return const [];

    final settingsRows = await _db.getAllSettings();
    final settings = settingsRows.isEmpty ? null : settingsRows.first;
    final showAmounts = settings?.showAmountsInNotifications ?? false;

    final generated = <LocalAlert>[];
    final snapshot = analysis.snapshot;
    final forecast = analysis.forecast;
    final utilization = snapshot.budgetUtilizationPercent;
    const engine = LocalFinancialEngine();
    final periodId = engine.activePeriodId(context);
    final userIdKey = context.userId ?? 1;
    final lowBalanceKey = 'LOW_BALANCE_10_PERCENT_${userIdKey}_$periodId';

    // 0. Mandatory Critical 10% Remaining Income Alert (with recovery)
    if (snapshot.totalIncomeMinor > 0) {
      final threshold10Minor = (snapshot.totalIncomeMinor * 10) ~/ 100;
      if (snapshot.availableBalanceMinor <= threshold10Minor) {
        final alreadyActive = await _db.hasActiveNotificationType(lowBalanceKey);
        if (!alreadyActive) {
          final remPct = snapshot.remainingIncomePercent;
          final alert = LocalAlert(
            title: 'CRITICAL: Your Salary Is Almost Finished!',
            message:
                'You have only ${_money(snapshot.availableBalanceMinor, context.currencyCode)} '
                'remaining (${remPct.toStringAsFixed(2)}% of your confirmed income; '
                'critical threshold is ${_money(threshold10Minor, context.currencyCode)}). '
                'Stop unnecessary purchases and reserve your remaining money for essential expenses.',
            type: lowBalanceKey,
            priority: 'CRITICAL',
            channelId: AppConstants.channelCriticalAlerts,
          );
          final rowId = await _db.insertAppNotification(AppNotificationsCompanion.insert(
            title: alert.title,
            message: alert.message,
            notificationType: alert.type,
          ));
          await _notificationService.show(
            id: rowId,
            title: alert.title,
            body: showAmounts
                ? alert.message
                : maskSensitivePreview(alert.message, context.currencyCode),
            channelId: alert.channelId,
          );
          generated.add(alert);
        }
      } else {
        await _db.markNotificationTypeRecovered(lowBalanceKey);
      }
    }

    final alerts = <LocalAlert>[];

    // 1. Spending thresholds (based on confirmed expenses vs budget base).
    if (utilization >= criticalThreshold) {
      alerts.add(LocalAlert(
        title: 'Critical: budget almost exhausted',
        message: 'You have used ${utilization.toStringAsFixed(0)}% of your budget. '
            'Only ${_fmt((100 - utilization).clamp(0, 100).toInt())}% remains '
            '(${_money(_remaining(context, snapshot), context.currencyCode)}). '
            'Avoid non-essential spending.',
        type: 'SPENDING_THRESHOLD',
        priority: 'CRITICAL',
        channelId: AppConstants.channelCriticalAlerts,
      ));
    } else if (utilization >= 85 && warningThreshold < 85) {
      alerts.add(LocalAlert(
        title: 'High spending: ${utilization.toStringAsFixed(0)}% used',
        message: 'You have used ${utilization.toStringAsFixed(0)}% of your budget. '
            'Consider reducing non-essential expenses. '
            'Remaining: ${_money(_remaining(context, snapshot), context.currencyCode)}.',
        type: 'SPENDING_THRESHOLD',
        priority: 'HIGH',
        channelId: AppConstants.channelAlerts,
      ));
    } else if (utilization >= warningThreshold) {
      alerts.add(LocalAlert(
        title: 'Spending at ${utilization.toStringAsFixed(0)}%',
        message: 'You have used ${utilization.toStringAsFixed(0)}% of your budget. '
            'Remaining: ${_money(_remaining(context, snapshot), context.currencyCode)}.',
        type: 'SPENDING_THRESHOLD',
        priority: 'WARNING',
        channelId: AppConstants.channelAlerts,
      ));
    }

    // 2. Salary depletion risk (only with enough data).
    if (forecast.hasEnoughData) {
      final projectedShortfall = forecast.projectedEndBalanceMinor < 0;
      final depletesBeforeSalary = forecast.predictedDepletionDate != null &&
          forecast.predictedDepletionDate!.isBefore(
              context.now.add(Duration(days: forecast.remainingDaysUntilSalary)));

      if (projectedShortfall || depletesBeforeSalary) {
        final lastsDays = snapshot.averageDailySpendingMinor > 0
            ? (snapshot.availableBalanceMinor > 0
                ? snapshot.availableBalanceMinor ~/ snapshot.averageDailySpendingMinor
                : 0)
            : forecast.remainingDaysUntilSalary;
        alerts.add(LocalAlert(
          title: 'Your salary may run out early',
          message: 'Your remaining '
              '${_money(snapshot.availableBalanceMinor, context.currencyCode)} may last only '
              '$lastsDays days at your current spending rate, but your next salary is expected in '
              '${forecast.remainingDaysUntilSalary} days. Review upcoming expenses and reserve '
              'money for essentials.',
          type: 'SALARY_DEPLETION',
          priority: 'CRITICAL',
          channelId: AppConstants.channelCriticalAlerts,
        ));
      }
    }

    // 3. Spending anomalies.
    for (final anomaly in analysis.anomalies) {
      alerts.add(LocalAlert(
        title: 'Unusual spending: ${anomaly.category}',
        message: anomaly.message,
        type: 'SPENDING_ANOMALY',
        priority: anomaly.severity,
        channelId: AppConstants.channelAlerts,
      ));
    }

    // 4. Savings progress.
    if (context.monthlySavingsTargetMinor > 0) {
      if (snapshot.totalSavingsMinor >= context.monthlySavingsTargetMinor) {
        alerts.add(LocalAlert(
          title: 'Savings target reached',
          message: 'You reached your monthly savings target of '
              '${_money(context.monthlySavingsTargetMinor, context.currencyCode)}.',
          type: 'SAVINGS_PROGRESS',
          priority: 'SUCCESS',
          channelId: AppConstants.channelGeneral,
        ));
      }
    }

    // 5. Positive feedback: expenses lower than previous month.
    final previousMonthExpenses = await _previousMonthExpenses(context);
    if (previousMonthExpenses > 0 &&
        snapshot.totalExpensesMinor > 0 &&
        snapshot.totalExpensesMinor < previousMonthExpenses) {
      final reduction = previousMonthExpenses - snapshot.totalExpensesMinor;
      final pct = (reduction / previousMonthExpenses * 100).round();
      alerts.add(LocalAlert(
        title: 'Your spending is lower than last month',
        message: 'You spent $pct% less than last month '
            '(${_money(reduction, context.currencyCode)} saved). Great job!',
        type: 'POSITIVE_FEEDBACK',
        priority: 'SUCCESS',
        channelId: AppConstants.channelGeneral,
      ));
    }

    // Persist + show, respecting deduplication, disabled categories, and quiet hours.
    final disabledCategories = _parseDisabledCategories(
        settings?.disabledNotificationCategories);
    final inQuietHours = _isQuietHours(
      context.now,
      settings?.quietHoursStart,
      settings?.quietHoursEnd,
    );

    for (final alert in alerts) {
      if (disabledCategories.contains(alert.type)) continue;
      final cooldown = alert.type == 'SPENDING_ANOMALY'
          ? _anomalyCooldownMinutes
          : _thresholdCooldownMinutes;
      final isDuplicate = await _db.hasRecentDuplicateNotification(
          alert.title, alert.message, cooldown);
      if (isDuplicate) continue;

      final rowId = await _db.insertAppNotification(AppNotificationsCompanion.insert(
        title: alert.title,
        message: alert.message,
        notificationType: alert.type,
      ));

      if (!inQuietHours) {
        final previewBody = showAmounts
            ? alert.message
            : maskSensitivePreview(alert.message, context.currencyCode);
        await _notificationService.show(
          id: rowId,
          title: alert.title,
          body: previewBody,
          channelId: alert.channelId,
        );
      }
      generated.add(alert);
    }
    return generated;
  }

  /// Masks exact monetary amounts for lock-screen privacy when
  /// [Settings.showAmountsInNotifications] is false.
  static String maskSensitivePreview(String message, String currencyCode) {
    final escaped = RegExp.escape(currencyCode);
    return message
        .replaceAll(
          RegExp('$escaped\\s*[\\d,]+(?:\\.\\d{1,2})?', caseSensitive: false),
          '$currencyCode •••',
        )
        .replaceAll(
          RegExp('[\\d,]+(?:\\.\\d{1,2})?\\s*$escaped', caseSensitive: false),
          '••• $currencyCode',
        );
  }

  static Set<String> _parseDisabledCategories(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => e.toString()).toSet();
    } catch (_) {
      return const {};
    }
  }

  static bool _isQuietHours(DateTime now, int? startHour, int? endHour) {
    if (startHour == null || endHour == null) return false;
    final h = now.hour;
    if (startHour == endHour) return false;
    if (startHour < endHour) {
      return h >= startHour && h < endHour;
    }
    // Overnight window, e.g. 22 -> 7
    return h >= startHour || h < endHour;
  }

  /// Emits the "analysis complete" notification for the 10-day analysis.
  Future<bool> notifyAnalysisComplete(String summary, {bool notificationsEnabled = true}) async {
    if (!notificationsEnabled) return false;
    const title = 'Your 10-day AI financial report is ready';
    if (await _db.hasRecentDuplicateNotification(title, summary, _thresholdCooldownMinutes)) {
      return false;
    }
    final id = await _db.insertAppNotification(AppNotificationsCompanion.insert(
      title: title,
      message: summary,
      notificationType: 'ANALYSIS_COMPLETE',
    ));
    await _notificationService.show(
      id: id,
      title: title,
      body: summary,
      channelId: AppConstants.channelAnalysis,
    );
    return true;
  }

  Future<int> _previousMonthExpenses(FinancialContext context) async {
    final start = DateTime(context.now.year, context.now.month - 1, 1);
    final end = DateTime(context.now.year, context.now.month, 1);
    final rows = await _db.getExpensesByDateRange(start, end);
    return rows.fold<int>(0, (sum, e) => sum + e.amount);
  }

  int _remaining(FinancialContext context, FinancialSnapshot snapshot) {
    final base = snapshot.totalIncomeMinor > 0
        ? snapshot.totalIncomeMinor
        : context.salaryMinor;
    return (base - snapshot.totalExpensesMinor - snapshot.totalSavingsMinor)
        .clamp(0, base);
  }

  String _money(int minor, String currency) {
    final negative = minor < 0;
    final abs = minor.abs();
    final major = abs ~/ 100;
    final rest = (abs % 100).toString().padLeft(2, '0');
    final grouped = major.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '${negative ? '-' : ''}$grouped.$rest $currency';
  }

  String _fmt(int value) => value.toString();
}
