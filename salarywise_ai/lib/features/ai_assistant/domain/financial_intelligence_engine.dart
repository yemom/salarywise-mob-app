import 'dart:math' as math;

import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/forecasting/domain/forecasting_engine.dart';

/// An insight produced by the local intelligence engine.
class FinancialInsight {
  /// Machine-readable kind, e.g. 'topCategory', 'unusualSpending'.
  final String kind;
  final String title;
  final String message;
  final int severity; // 0 info, 1 suggestion, 2 warning, 3 critical

  const FinancialInsight({
    required this.kind,
    required this.title,
    required this.message,
    this.severity = 0,
  });
}

/// Month-over-month comparison result.
class MonthComparison {
  final int currentExpenses;
  final int previousExpenses;
  final int currentIncome;
  final int previousIncome;

  const MonthComparison({
    required this.currentExpenses,
    required this.previousExpenses,
    required this.currentIncome,
    required this.previousIncome,
  });

  /// Percentage change in expenses (positive = more spending).
  int get expenseChangePercent {
    if (previousExpenses <= 0) return currentExpenses > 0 ? 100 : 0;
    return (((currentExpenses - previousExpenses) / previousExpenses) * 100)
        .round();
  }

  /// Percentage change in income (positive = more income).
  int get incomeChangePercent {
    if (previousIncome <= 0) return currentIncome > 0 ? 100 : 0;
    return (((currentIncome - previousIncome) / previousIncome) * 100).round();
  }
}

/// Complete analysis output used by the dashboard, chatbot and background job.
class FinancialAnalysisResult {
  final int totalIncome;
  final int totalExpenses;
  final int availableBalance;
  final int averageDailySpending;
  final int predictedExpenses;
  final int predictedEndBalance;
  final DateTime? predictedDepletionDate;
  final String financialRiskLevel;
  final String summary;
  final List<FinancialInsight> insights;
  final Map<String, int> categorySpending;
  final MonthComparison comparison;
  final ForecastResult forecast;

  const FinancialAnalysisResult({
    required this.totalIncome,
    required this.totalExpenses,
    required this.availableBalance,
    required this.averageDailySpending,
    required this.predictedExpenses,
    required this.predictedEndBalance,
    required this.predictedDepletionDate,
    required this.financialRiskLevel,
    required this.summary,
    required this.insights,
    required this.categorySpending,
    required this.comparison,
    required this.forecast,
  });

  Map<String, dynamic> toJson() => {
        'totalIncome': totalIncome,
        'totalExpenses': totalExpenses,
        'availableBalance': availableBalance,
        'averageDailySpending': averageDailySpending,
        'predictedExpenses': predictedExpenses,
        'predictedEndBalance': predictedEndBalance,
        'predictedDepletionDate': predictedDepletionDate?.toIso8601String(),
        'financialRiskLevel': financialRiskLevel,
        'summary': summary,
        'categorySpending': categorySpending,
      };
}

/// Local financial intelligence engine - works fully offline.
///
/// Every output derives from real database records; no transactions are
/// invented.
class FinancialIntelligenceEngine {
  FinancialIntelligenceEngine._();

  /// Analyze a set of records.
  static FinancialAnalysisResult analyze({
    required List<IncomeData> income,
    required List<Expense> expenses,
    required List<ExpenseCategory> categories,
    required List<Saving> savings,
    required String currency,
    required DateTime now,
    required DateTime periodStart,
    required DateTime periodEnd,
    required int monthlySavingsTarget,
  }) {
    final categoryById = {for (final c in categories) c.id: c};

    final periodIncome = income
        .where((i) =>
            !i.date.isBefore(periodStart) && !i.date.isAfter(periodEnd))
        .fold<int>(0, (s, i) => s + i.amount);
    final periodExpensesList = expenses
        .where((e) =>
            !e.date.isBefore(periodStart) && !e.date.isAfter(periodEnd))
        .toList();
    final periodExpenses =
        periodExpensesList.fold<int>(0, (s, e) => s + e.amount);
    final periodSavings = savings
        .where((s) =>
            !s.date.isBefore(periodStart) && !s.date.isAfter(periodEnd))
        .fold<int>(0, (s, e) => s + e.amount);

    final available = periodIncome - periodExpenses - periodSavings;

    // Category aggregation.
    final categorySpending = <String, int>{};
    for (final e in periodExpensesList) {
      final name = categoryById[e.categoryId]?.name ?? 'Other';
      categorySpending[name] = (categorySpending[name] ?? 0) + e.amount;
    }
    final sortedCategories = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Average daily spending over elapsed days.
    final elapsedDays = math.max(1, now.difference(periodStart).inDays + 1);
    final avgDaily = (periodExpenses / elapsedDays).round();

    // Forecast.
    final forecast = ForecastingEngine.forecast(
      expenses: expenses,
      categories: categories,
      availableBalanceMinor: available,
      currency: currency,
      now: now,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );

    // Previous-month comparison.
    final prevMonthEnd = DateTime(periodStart.year, periodStart.month, 0);
    final prevMonthStart = DateTime(prevMonthEnd.year, prevMonthEnd.month, 1);
    final prevExpenses = expenses
        .where((e) =>
            !e.date.isBefore(prevMonthStart) && !e.date.isAfter(prevMonthEnd))
        .fold<int>(0, (s, e) => s + e.amount);
    final prevIncome = income
        .where((i) =>
            !i.date.isBefore(prevMonthStart) && !i.date.isAfter(prevMonthEnd))
        .fold<int>(0, (s, i) => s + i.amount);
    final comparison = MonthComparison(
      currentExpenses: periodExpenses,
      previousExpenses: prevExpenses,
      currentIncome: periodIncome,
      previousIncome: prevIncome,
    );

    // Unusual spending detection: a category this month spending more than
    // 1.5x its average over prior months, with at least one prior month.
    final insights = <FinancialInsight>[];
    final priorMonths = _priorMonthsWithExpenses(
        expenses, categoryById, periodStart, monthsBack: 3);
    for (final entry in sortedCategories) {
      final history = priorMonths[entry.key];
      if (history == null || history.isEmpty) continue;
      final avg = history.fold<int>(0, (s, v) => s + v) ~/ history.length;
      if (avg > 0 && entry.value > avg * 1.5) {
        insights.add(FinancialInsight(
          kind: 'unusualSpending',
          title: 'Unusual ${entry.key} spending',
          message:
              'Your ${entry.key} spending this month is ${_fmt(entry.value, currency)}, '
              'about ${((entry.value / avg) * 100).round()}% of your usual '
              '${_fmt(avg, currency)}.',
          severity: 2,
        ));
      }
    }

    // Top category insight.
    if (sortedCategories.isNotEmpty) {
      final top = sortedCategories.first;
      final share = periodExpenses == 0
          ? 0
          : ((top.value / periodExpenses) * 100).round();
      insights.add(FinancialInsight(
        kind: 'topCategory',
        title: 'Largest spending category',
        message:
            '${top.key} is your largest category at ${_fmt(top.value, currency)} '
            '($share% of this month\'s spending).',
        severity: 0,
      ));
    }

    // Pace insight.
    final timeProgress =
        (now.difference(periodStart).inDays / math.max(1, periodEnd.difference(periodStart).inDays))
            .clamp(0.0, 1.0);
    final spendProgress =
        periodIncome <= 0 ? 0.0 : (periodExpenses / periodIncome).clamp(0.0, 2.0);
    if (periodIncome > 0 && spendProgress > timeProgress + 0.2) {
      insights.add(FinancialInsight(
        kind: 'spendingPace',
        title: 'Spending faster than the month progresses',
        message:
            'You have spent ${(spendProgress * 100).round()}% of this month\'s income '
            'while only ${(timeProgress * 100).round()}% of the month has passed.',
        severity: 2,
      ));
    }

    // Depletion insight.
    if (forecast.willRunOutBeforeNextSalary && available > 0) {
      insights.add(FinancialInsight(
        kind: 'depletion',
        title: 'Salary may run out early',
        message:
            'At your current spending rate, your remaining balance could run out '
            'around ${_dateLabel(forecast.estimatedDepletionDate)} - before your next salary.',
        severity: 3,
      ));
    }

    // Savings insight.
    if (monthlySavingsTarget > 0 && periodSavings < monthlySavingsTarget) {
      insights.add(FinancialInsight(
        kind: 'savings',
        title: 'Savings target not reached yet',
        message:
            'You have saved ${_fmt(periodSavings, currency)} of your '
            '${_fmt(monthlySavingsTarget, currency)} monthly target.',
        severity: 1,
      ));
    }

    // Comparison insight.
    if (prevExpenses > 0) {
      final change = comparison.expenseChangePercent;
      final direction = change >= 0 ? 'increased' : 'decreased';
      insights.add(FinancialInsight(
        kind: 'comparison',
        title: 'Compared with last month',
        message:
            'Spending has $direction by ${change.abs()}% compared with last month '
            '(${_fmt(prevExpenses, currency)} -> ${_fmt(periodExpenses, currency)}).',
        severity: change > 20 ? 2 : 0,
      ));
    }

    // Risk level.
    final String risk;
    if (available < 0 || (periodIncome > 0 && periodExpenses >= periodIncome)) {
      risk = 'critical';
    } else if (forecast.willRunOutBeforeNextSalary ||
        (periodIncome > 0 && periodExpenses >= periodIncome * 0.9)) {
      risk = 'warning';
    } else if (periodIncome > 0 && periodExpenses >= periodIncome * 0.7) {
      risk = 'moderate';
    } else if (periodIncome > 0) {
      risk = 'good';
    } else {
      risk = 'moderate';
    }

    // Summary text.
    final summary = _buildSummary(
      currency: currency,
      periodIncome: periodIncome,
      periodExpenses: periodExpenses,
      available: available,
      predictedEnd: forecast.predictedEndOfPeriodBalance.minorUnits,
      isWithinBudget: periodExpenses <= periodIncome,
    );

    return FinancialAnalysisResult(
      totalIncome: periodIncome,
      totalExpenses: periodExpenses,
      availableBalance: available,
      averageDailySpending: avgDaily,
      predictedExpenses: forecast.predictedRemainingExpenses.minorUnits,
      predictedEndBalance: forecast.predictedEndOfPeriodBalance.minorUnits,
      predictedDepletionDate: forecast.estimatedDepletionDate,
      financialRiskLevel: risk,
      summary: summary,
      insights: insights,
      categorySpending: categorySpending,
      comparison: comparison,
      forecast: forecast,
    );
  }

  static String _buildSummary({
    required String currency,
    required int periodIncome,
    required int periodExpenses,
    required int available,
    required int predictedEnd,
    required bool isWithinBudget,
  }) {
    if (periodIncome <= 0 && periodExpenses <= 0) {
      return 'No financial records for this month yet. Add your salary or '
          'income and expenses to see a personalized summary.';
    }
    final buffer = StringBuffer();
    buffer.write('Your income this month is ${_fmt(periodIncome, currency)}. ');
    buffer.write('You have spent ${_fmt(periodExpenses, currency)}. ');
    buffer.write('Your remaining balance is ${_fmt(available, currency)}. ');
    buffer.write(isWithinBudget
        ? 'Your spending is currently within your budget. '
        : 'Your spending has exceeded your income this month. ');
    if (predictedEnd >= 0) {
      buffer.write(
          'Based on your current spending pattern, you are expected to finish '
          'the month with approximately ${_fmt(predictedEnd, currency)}.');
    } else {
      buffer.write(
          'Based on your current spending pattern, you may be short by '
          'approximately ${_fmt(-predictedEnd, currency)} before the month ends.');
    }
    return buffer.toString();
  }

  /// Map category name -> per-month totals for the [monthsBack] months before
  /// [periodStart].
  static Map<String, List<int>> _priorMonthsWithExpenses(
    List<Expense> expenses,
    Map<int, ExpenseCategory> categoryById,
    DateTime periodStart, {
    required int monthsBack,
  }) {
    final result = <String, List<int>>{};
    for (var i = 1; i <= monthsBack; i++) {
      final monthStart = DateTime(periodStart.year, periodStart.month - i, 1);
      final monthEnd = DateTime(periodStart.year, periodStart.month - i + 1, 0);
      final totals = <String, int>{};
      for (final e in expenses) {
        if (e.date.isBefore(monthStart) || e.date.isAfter(monthEnd)) continue;
        final name = categoryById[e.categoryId]?.name ?? 'Other';
        totals[name] = (totals[name] ?? 0) + e.amount;
      }
      for (final entry in totals.entries) {
        result.putIfAbsent(entry.key, () => []).add(entry.value);
      }
    }
    return result;
  }

  static String _dateLabel(DateTime? date) {
    if (date == null) return 'the end of the month';
    return '${date.day}/${date.month}/${date.year}';
  }

  static String _fmt(int minor, String currency) {
    return Money.fromMinor(minor, currency)
        .toDisplayString(fractionDigits: 2);
  }
}
