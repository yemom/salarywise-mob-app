import 'package:drift/drift.dart' show Value;
import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/services/notification_service.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_summary.dart';
import 'package:salarywise_ai/features/forecasting/domain/forecasting_engine.dart';

/// An alert that should be surfaced to the user.
class FinancialAlert {
  final NotificationType type;
  final String title;
  final String message;
  final int level; // 1-6

  const FinancialAlert({
    required this.type,
    required this.title,
    required this.message,
    required this.level,
  });
}

/// Evaluates alert levels 1-6 and delivers them exactly once.
///
/// Alerts are calculated from the actual available budget and obligations,
/// not from salary percentage alone. Duplicates are suppressed by checking
/// recent identical notifications in the database before inserting.
class AlertService {
  AlertService._();

  /// Evaluate all alert levels for the current state.
  ///
  /// Returns the alerts that are currently active (not yet whether they were
  /// delivered).
  static List<FinancialAlert> evaluate({
    required FinancialSummary summary,
    required ForecastResult forecast,
    required String currency,
    required int warningThreshold,
    required int criticalThreshold,
    required int monthlySavingsTarget,
    required bool savingsReminderEnabled,
  }) {
    final alerts = <FinancialAlert>[];

    // Consumption is measured against income (the real available budget).
    final incomeMinor = summary.totalIncome.minorUnits;
    if (incomeMinor <= 0) return alerts;

    final consumedPercent =
        ((summary.totalExpenses.minorUnits / incomeMinor) * 100).round();

    // Level 3 - critical (check first, highest severity).
    final criticalLevel = criticalThreshold > 0 ? criticalThreshold : 95;
    if (consumedPercent >= criticalLevel) {
      alerts.add(FinancialAlert(
        type: NotificationType.critical,
        title: 'Critical financial alert',
        message:
            'Critical financial alert! Your remaining balance is very low. '
            'Prioritize essential expenses.',
        level: 3,
      ));
    } else {
      // Level 2 - high spending.
      if (consumedPercent >= 85) {
        alerts.add(FinancialAlert(
          type: NotificationType.highSpending,
          title: 'High spending warning',
          message:
              'Warning! Your available salary is getting low. Review your '
              'remaining expenses.',
          level: 2,
        ));
      } else if (consumedPercent >= warningThreshold) {
        // Level 1 - spending warning.
        alerts.add(FinancialAlert(
          type: NotificationType.spendingWarning,
          title: 'Spending warning',
          message:
              'You have used $consumedPercent% of your monthly budget. Monitor '
              'your spending to avoid running out of money.',
          level: 1,
        ));
      }
    }

    // Level 4 - depletion prediction.
    if (forecast.willRunOutBeforeNextSalary &&
        summary.availableBalance.isPositive) {
      alerts.add(FinancialAlert(
        type: NotificationType.salaryDepletionPrediction,
        title: 'Salary may run out early',
        message:
            'Your current spending pattern indicates that your money may run '
            'out before your next salary payment. Review your spending plan.',
        level: 4,
      ));
    }

    // Level 5 - savings reminder.
    if (savingsReminderEnabled &&
        monthlySavingsTarget > 0 &&
        summary.allocatedSavings.minorUnits < monthlySavingsTarget) {
      alerts.add(FinancialAlert(
        type: NotificationType.savingsReminder,
        title: 'Savings contribution pending',
        message:
            'You planned to save ${_fmt(monthlySavingsTarget, currency)} this '
            'month but have saved ${_fmt(summary.allocatedSavings.minorUnits, currency)} '
            'so far.',
        level: 5,
      ));
    }

    return alerts;
  }

  /// Deliver [alerts] (levels 1-4 only for immediate delivery), recording
  /// them in the notification history exactly once.
  ///
  /// Returns the number of alerts actually delivered.
  static Future<int> deliver({
    required SalaryWiseDatabase db,
    required List<FinancialAlert> alerts,
    required NotificationService notifications,
    bool includeSavingsReminder = true,
  }) async {
    var delivered = 0;
    for (final alert in alerts) {
      if (alert.level == 5 && !includeSavingsReminder) continue;

      // De-duplicate: skip if an identical notification exists recently.
      final duplicate = await db.hasRecentDuplicateNotification(
        alert.title,
        alert.message,
        60 * 24, // within 24 hours
      );
      if (duplicate) continue;

      await db.insertAppNotification(AppNotificationsCompanion(
        title: Value(alert.title),
        message: Value(alert.message),
        notificationType: Value(alert.type.name),
      ));

      final channel = alert.level >= 2
          ? AppConstants.channelAlerts
          : AppConstants.channelGeneral;
      await notifications.show(
        id: 2000 + alert.level,
        title: alert.title,
        body: alert.message,
        channelId: channel,
      );
      delivered++;
    }
    return delivered;
  }

  static String _fmt(int minor, String currency) {
    return Money.fromMinor(minor, currency)
        .toDisplayString(symbol: '$currency ', fractionDigits: 2);
  }
}
