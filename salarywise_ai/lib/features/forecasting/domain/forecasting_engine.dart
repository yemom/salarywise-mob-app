import 'dart:math' as math;

import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_calculator.dart';

/// Confidence in a forecast, based on the amount of history available.
enum ForecastConfidence {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case ForecastConfidence.low:
        return 'Low';
      case ForecastConfidence.medium:
        return 'Medium';
      case ForecastConfidence.high:
        return 'High';
    }
  }
}

/// Result of the salary forecasting engine.
class ForecastResult {
  final Money averageDailySpending;
  final Money averageWeeklySpending;
  final Money averageMonthlySpending;
  final Money predictedRemainingExpenses;
  final Money predictedEndOfPeriodBalance;
  final Money expectedSavings;
  final DateTime? estimatedDepletionDate;
  final Money predictedShortfall;
  final int remainingDays;
  final ForecastConfidence confidence;

  /// True when there is not enough history for a reliable forecast.
  final bool isPreliminary;

  const ForecastResult({
    required this.averageDailySpending,
    required this.averageWeeklySpending,
    required this.averageMonthlySpending,
    required this.predictedRemainingExpenses,
    required this.predictedEndOfPeriodBalance,
    required this.expectedSavings,
    required this.estimatedDepletionDate,
    required this.predictedShortfall,
    required this.remainingDays,
    required this.confidence,
    required this.isPreliminary,
  });

  /// Whether the balance is predicted to run out before the next salary.
  bool get willRunOutBeforeNextSalary =>
      predictedEndOfPeriodBalance.isNegative ||
      (estimatedDepletionDate != null && remainingDays > 0);
}

/// Intelligent salary forecasting engine.
///
/// Uses real expense history, separates fixed from variable spending,
/// excludes future-dated transactions, and handles zero/missing history.
class ForecastingEngine {
  ForecastingEngine._();

  /// Minimum days of history for a non-preliminary forecast.
  static const int _minObservedDays = 7;

  /// Compute a forecast.
  ///
  /// [expenses] should contain all expense records (history + current).
  /// [categories] map expense category names to classify fixed vs variable.
  /// [availableBalanceMinor] is the current spendable balance.
  /// [periodEnd] is the next salary date (or end of month).
  static ForecastResult forecast({
    required List<Expense> expenses,
    required List<ExpenseCategory> categories,
    required int availableBalanceMinor,
    required String currency,
    required DateTime now,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) {
    final categoryById = {for (final c in categories) c.id: c};

    // Only historical expenses (up to now) count for averages.
    final historical = expenses
        .where((e) => !e.date.isAfter(now))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // Determine the observation window: from earliest expense (or period
    // start) up to now, capped at 90 days.
    DateTime observedStart;
    if (historical.isEmpty) {
      observedStart = now.subtract(const Duration(days: 1));
    } else {
      observedStart = historical.first.date.isBefore(periodStart)
          ? historical.first.date
          : periodStart;
    }
    final maxWindowStart = now.subtract(const Duration(days: 90));
    if (observedStart.isBefore(maxWindowStart)) observedStart = maxWindowStart;

    final observedDays = math.max(1, now.difference(observedStart).inDays + 1);

    int totalVariableMinor = 0;
    int totalFixedMinor = 0;
    for (final e in historical) {
      final name = categoryById[e.categoryId]?.name.toLowerCase() ?? '';
      if (FinancialCalculator.isEssentialCategory(name)) {
        totalFixedMinor += e.amount;
      } else {
        totalVariableMinor += e.amount;
      }
    }

    // Average daily *variable* spending drives the prediction; fixed costs
    // are treated as scheduled obligations.
    final avgDailyVariable =
        observedDays == 0 ? 0 : (totalVariableMinor / observedDays).round();
    final avgDailyAll =
        observedDays == 0 ? 0 : ((totalVariableMinor + totalFixedMinor) / observedDays).round();

    final remainingDays = math.max(0, periodEnd.difference(now).inDays);
    final predictedRemainingExpenses = avgDailyVariable * remainingDays;

    // Upcoming fixed obligations: recurring expenses not yet recorded in the
    // remaining period, estimated from the last recorded occurrence.
    final upcomingFixed = _estimateUpcomingFixedObligations(
      historical: historical,
      categoryById: categoryById,
      periodEnd: periodEnd,
      now: now,
    );

    final predictedEndBalance =
        availableBalanceMinor - predictedRemainingExpenses - upcomingFixed;
    final expectedSavingsMinor = math.max(0, predictedEndBalance);

    // Depletion date from average daily *all* spending.
    DateTime? depletionDate;
    if (avgDailyAll > 0 && availableBalanceMinor > 0) {
      final daysUntilDepletion = availableBalanceMinor ~/ avgDailyAll;
      final candidate = now.add(Duration(days: daysUntilDepletion));
      if (!candidate.isAfter(periodEnd)) {
        depletionDate = candidate;
      }
    }

    final shortfall =
        predictedEndBalance < 0 ? -predictedEndBalance : 0;

    final confidence = _confidenceFor(observedDays, historical.length);
    // Sparse history (few records) is also considered preliminary.
    final isPreliminary = observedDays < _minObservedDays || historical.length < 3;

    return ForecastResult(
      averageDailySpending: Money.fromMinor(avgDailyAll, currency),
      averageWeeklySpending: Money.fromMinor(avgDailyAll * 7, currency),
      averageMonthlySpending: Money.fromMinor(avgDailyAll * 30, currency),
      predictedRemainingExpenses:
          Money.fromMinor(predictedRemainingExpenses, currency),
      predictedEndOfPeriodBalance:
          Money.fromMinor(predictedEndBalance, currency),
      expectedSavings: Money.fromMinor(expectedSavingsMinor, currency),
      estimatedDepletionDate: depletionDate,
      predictedShortfall: Money.fromMinor(shortfall, currency),
      remainingDays: remainingDays,
      confidence: confidence,
      isPreliminary: isPreliminary,
    );
  }

  /// Estimate fixed obligations for the remaining period.
  ///
  /// For each recurring expense seen in history, if no instance exists in the
  /// current period yet, add its most recent amount.
  static int _estimateUpcomingFixedObligations({
    required List<Expense> historical,
    required Map<int, ExpenseCategory> categoryById,
    required DateTime periodEnd,
    required DateTime now,
  }) {
    // Group recurring expenses by title.
    final lastByTitle = <String, Expense>{};
    for (final e in historical) {
      if (!e.isRecurring) continue;
      final existing = lastByTitle[e.title];
      if (existing == null || e.date.isAfter(existing.date)) {
        lastByTitle[e.title] = e;
      }
    }

    int total = 0;
    for (final entry in lastByTitle.values) {
      final last = entry;
      // Has it already been recorded in the upcoming window?
      final recordedThisPeriod = historical.any((e) =>
          e.title == last.title &&
          !e.date.isBefore(now) &&
          !e.date.isAfter(periodEnd));
      if (!recordedThisPeriod) {
        total += last.amount;
      }
    }
    return total;
  }

  static ForecastConfidence _confidenceFor(int observedDays, int recordCount) {
    if (observedDays >= 30 && recordCount >= 10) return ForecastConfidence.high;
    if (observedDays >= 7 && recordCount >= 3) return ForecastConfidence.medium;
    return ForecastConfidence.low;
  }

  /// Next salary payment date for a user configuration.
  static DateTime nextSalaryDate({
    required DateTime now,
    required SalaryFrequency frequency,
    required int paymentDay,
  }) {
    return FutureDateHelper.nextPaymentDate(
      now,
      frequency: frequency,
      paymentDay: paymentDay,
    );
  }
}

/// Helper to keep forecast code independent from presentation utilities.
class FutureDateHelper {
  FutureDateHelper._();

  static DateTime nextPaymentDate(
    DateTime from, {
    required SalaryFrequency frequency,
    required int paymentDay,
  }) {
    switch (frequency) {
      case SalaryFrequency.weekly:
        return from.add(const Duration(days: 7));
      case SalaryFrequency.biweekly:
        return from.add(const Duration(days: 14));
      case SalaryFrequency.monthly:
      case SalaryFrequency.custom:
        final daysInMonth = DateTime(from.year, from.month + 1, 0).day;
        var candidate =
            DateTime(from.year, from.month, paymentDay.clamp(1, daysInMonth));
        if (!candidate.isAfter(from)) {
          final nextMonthDays = DateTime(from.year, from.month + 2, 0).day;
          candidate = DateTime(
              from.year, from.month + 1, paymentDay.clamp(1, nextMonthDays));
        }
        return candidate;
    }
  }
}
