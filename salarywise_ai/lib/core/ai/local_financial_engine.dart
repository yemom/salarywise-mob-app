
import 'dart:math' as math;

import 'models.dart';

/// Local financial intelligence engine.
///
/// Pure Dart, fully offline, and grounded strictly in the supplied records.
/// It never invents transactions: when data is insufficient it says so instead
/// of producing a misleading forecast.
class LocalFinancialEngine {
  const LocalFinancialEngine();

  static const int _daysForMinimumForecast = 3;
  static const int _daysForGoodConfidence = 10;
  static const int _daysForHighConfidence = 21;

  // ---------------------------------------------------------------------------
  // Full analysis
  // ---------------------------------------------------------------------------
  FinancialAnalysisResult analyze(FinancialContext context) {
    final snapshot = buildSnapshot(context);
    final forecast = forecastSalary(context, snapshot);
    final anomalies = detectAnomalies(context);
    final recommendations = recommend(context, snapshot, forecast);
    final risk = assessRisk(context, snapshot, forecast);
    final summary = buildSummary(context, snapshot, forecast, risk);
    return FinancialAnalysisResult(
      snapshot: snapshot,
      forecast: forecast,
      anomalies: anomalies,
      recommendations: recommendations,
      riskLevel: risk,
      summary: summary,
    );
  }

  // ---------------------------------------------------------------------------
  // Snapshot: Total Income - Total Expenses - Allocated Savings
  // ---------------------------------------------------------------------------
  FinancialSnapshot buildSnapshot(FinancialContext context) {
    final monthExpenses = _expensesThisMonth(context);
    final monthIncomes = _incomesThisMonth(context);
    final monthSavings = _savingsThisMonth(context);

    final totalIncome = monthIncomes.fold<int>(0, (sum, e) => sum + e.amountMinor);
    final totalExpenses = monthExpenses.fold<int>(0, (sum, e) => sum + e.amountMinor);
    final totalSavings = monthSavings.fold<int>(0, (sum, e) => sum + e.amountMinor);
    final balance = totalIncome - totalExpenses - totalSavings;

    final observedDays = math.max(1, context.now.day);
    final averageDaily = totalExpenses ~/ observedDays;

    final budgetBase = totalIncome > 0 ? totalIncome : context.salaryMinor;
    final consumed = totalExpenses + totalSavings;
    final utilization = budgetBase > 0
        ? (consumed / budgetBase) * 100.0
        : 0.0;

    return FinancialSnapshot(
      totalIncomeMinor: totalIncome,
      totalExpensesMinor: totalExpenses,
      totalSavingsMinor: totalSavings,
      availableBalanceMinor: balance,
      budgetUtilizationPercent: utilization,
      averageDailySpendingMinor: averageDaily,
      currencyCode: context.currencyCode,
    );
  }

  // ---------------------------------------------------------------------------
  // Salary forecasting
  // ---------------------------------------------------------------------------
  SalaryForecast forecastSalary(FinancialContext context, FinancialSnapshot snapshot) {
    final avgDaily = snapshot.averageDailySpendingMinor;
    final daysUntilSalary = daysUntilNextSalary(context);
    final historyDays = _historyDays(context);

    final hasEnough = historyDays >= _daysForMinimumForecast && avgDaily > 0;
    final predictedRemaining = hasEnough ? avgDaily * daysUntilSalary : 0;
    final projectedEnd = snapshot.availableBalanceMinor - predictedRemaining;

    DateTime? depletionDate;
    if (hasEnough && snapshot.availableBalanceMinor > 0) {
      final daysLeft = snapshot.availableBalanceMinor ~/ math.max(1, avgDaily);
      depletionDate = _dateOnly(context.now).add(Duration(days: daysLeft));
    }

    final confidence = historyDays >= _daysForHighConfidence
        ? 0.9
        : historyDays >= _daysForGoodConfidence
            ? 0.7
            : historyDays >= _daysForMinimumForecast
                ? 0.5
                : 0.2;

    return SalaryForecast(
      averageDailySpendingMinor: avgDaily,
      averageWeeklySpendingMinor: avgDaily * 7,
      predictedRemainingExpensesMinor: predictedRemaining,
      projectedEndBalanceMinor: projectedEnd,
      predictedDepletionDate: depletionDate,
      remainingDaysUntilSalary: daysUntilSalary,
      confidence: confidence,
      hasEnoughData: hasEnough,
    );
  }

  /// Days until the next salary payment date (handles month rollover).
  int daysUntilNextSalary(FinancialContext context) {
    final today = _dateOnly(context.now);
    final paymentDay = context.salaryPaymentDay.clamp(1, 31);
    var next = DateTime(today.year, today.month,
        paymentDay.clamp(1, _daysInMonth(today.year, today.month)));
    if (!next.isAfter(today)) {
      final followingMonth = DateTime(today.year, today.month + 1, 1);
      next = DateTime(followingMonth.year, followingMonth.month,
          paymentDay.clamp(1, _daysInMonth(followingMonth.year, followingMonth.month)));
    }
    return next.difference(today).inDays;
  }

  // ---------------------------------------------------------------------------
  // Anomaly detection
  // ---------------------------------------------------------------------------
  List<SpendingAnomaly> detectAnomalies(FinancialContext context) {
    final anomalies = <SpendingAnomaly>[];

    // Per-category anomalies require at least a week of history.
    final byCategory = <String, List<ExpenseEntry>>{};
    for (final expense in context.expenses) {
      byCategory.putIfAbsent(expense.category, () => []).add(expense);
    }

    final today = _dateOnly(context.now);
    for (final entry in byCategory.entries) {
      final records = entry.value;
      final firstDate = records
          .map((r) => _dateOnly(r.date))
          .reduce((a, b) => a.isBefore(b) ? a : b);
      final observedDays = math.max(1, today.difference(firstDate).inDays + 1);
      if (observedDays < 7) continue; // insufficient data - no alert

      final total = records.fold<int>(0, (sum, r) => sum + r.amountMinor);
      final averageDaily = total ~/ observedDays;
      if (averageDaily <= 0) continue;

      final todaySpend = records
          .where((r) => _sameDay(r.date, context.now))
          .fold<int>(0, (sum, r) => sum + r.amountMinor);
      if (todaySpend <= 0) continue;

      final multiplier = todaySpend / averageDaily;
      if (multiplier >= 2.5) {
        anomalies.add(SpendingAnomaly(
          category: entry.key,
          actualMinor: todaySpend,
          expectedMinor: averageDaily,
          multiplier: multiplier,
          severity: multiplier >= 4 ? 'HIGH' : 'WARNING',
          message: 'Unusual spending detected! Your ${entry.key} spending today is '
              'approximately ${multiplier.toStringAsFixed(1)}x your usual daily average.',
        ));
      }
    }
    return anomalies;
  }

  // ---------------------------------------------------------------------------
  // Recommendations
  // ---------------------------------------------------------------------------
  List<FinancialRecommendation> recommend(
      FinancialContext context, FinancialSnapshot snapshot, SalaryForecast forecast) {
    final recommendations = <FinancialRecommendation>[];
    final currency = context.currencyCode;
    final income = snapshot.totalIncomeMinor;

    if (income > 0) {
      // 50/30/20 method
      final needs = income * 50 ~/ 100;
      final wants = income * 30 ~/ 100;
      final savingsTarget = income * 20 ~/ 100;
      recommendations.add(FinancialRecommendation(
        type: '50_30_20',
        title: '50/30/20 budget plan',
        message: 'Of your income of ${_money(income, currency)}, aim for '
            '${_money(needs, currency)} needs, ${_money(wants, currency)} wants and '
            '${_money(savingsTarget, currency)} savings or debt repayment.',
        amountMinor: savingsTarget,
        priority: 'INFO',
      ));

      // Category concentration: identify the highest category
      final monthExpenses = _expensesThisMonth(context);
      if (monthExpenses.isNotEmpty) {
        final byCategory = <String, int>{};
        for (final e in monthExpenses) {
          byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amountMinor;
        }
        final top = byCategory.entries.reduce((a, b) => a.value >= b.value ? a : b);
        final share = top.value / math.max(1, snapshot.totalExpensesMinor) * 100;
        if (share >= 30) {
          final reduction = top.value * 20 ~/ 100;
          recommendations.add(FinancialRecommendation(
            type: 'CATEGORY_REDUCTION',
            title: 'Review ${top.key} spending',
            message: '${top.key} is ${share.toStringAsFixed(0)}% of your expenses '
                '(${_money(top.value, currency)}). Reducing it by 20% would free '
                '${_money(reduction, currency)} for savings.',
            amountMinor: reduction,
            priority: share >= 45 ? 'WARNING' : 'INFO',
          ));
        }
      }

      if (snapshot.availableBalanceMinor < 0) {
        recommendations.add(FinancialRecommendation(
          type: 'NEGATIVE_BALANCE',
          title: 'Your balance is negative',
          message: 'Expenses exceed income. Pause non-essential spending immediately.',
          amountMinor: snapshot.availableBalanceMinor,
          priority: 'CRITICAL',
        ));
      } else if (snapshot.totalSavingsMinor < savingsTarget) {
        final gap = savingsTarget - snapshot.totalSavingsMinor;
        recommendations.add(FinancialRecommendation(
          type: 'SAVINGS_GAP',
          title: 'Increase your savings',
          message: 'Save ${_money(gap, currency)} more to reach a 20% savings target.',
          amountMinor: gap,
          priority: 'WARNING',
        ));
      }
    }

    if (forecast.hasEnoughData && forecast.projectedEndBalanceMinor < 0) {
      recommendations.add(FinancialRecommendation(
        type: 'FORECAST_SHORTFALL',
        title: 'Projected shortfall before salary',
        message: 'At your current pace you may run short by '
            '${_money(-forecast.projectedEndBalanceMinor, currency)} before your next salary.',
        amountMinor: -forecast.projectedEndBalanceMinor,
        priority: 'CRITICAL',
      ));
    }

    if (context.monthlySavingsTargetMinor > 0 &&
        snapshot.totalSavingsMinor < context.monthlySavingsTargetMinor) {
      recommendations.add(FinancialRecommendation(
        type: 'SAVINGS_TARGET',
        title: 'Monthly savings target in progress',
        message: 'You saved ${_money(snapshot.totalSavingsMinor, currency)} of your '
            '${_money(context.monthlySavingsTargetMinor, currency)} target.',
        amountMinor: context.monthlySavingsTargetMinor - snapshot.totalSavingsMinor,
        priority: 'INFO',
      ));
    }

    // Emergency fund guidance: 3 months of average expenses
    if (snapshot.totalExpensesMinor > 0) {
      final emergencyTarget = snapshot.totalExpensesMinor * 3;
      recommendations.add(FinancialRecommendation(
        type: 'EMERGENCY_FUND',
        title: 'Emergency fund goal',
        message: 'A 3-month emergency fund based on your spending is about '
            '${_money(emergencyTarget, currency)}.',
        amountMinor: emergencyTarget,
        priority: 'INFO',
      ));
    }
    return recommendations;
  }

  // ---------------------------------------------------------------------------
  // Risk assessment
  // ---------------------------------------------------------------------------
  RiskLevel assessRisk(
      FinancialContext context, FinancialSnapshot snapshot, SalaryForecast forecast) {
    if (snapshot.availableBalanceMinor < 0) return RiskLevel.critical;
    final utilization = snapshot.budgetUtilizationPercent;
    if (utilization >= 95) return RiskLevel.critical;
    if (forecast.hasEnoughData && forecast.projectedEndBalanceMinor < 0) {
      return RiskLevel.high;
    }
    if (utilization >= 85) return RiskLevel.high;
    if (utilization >= 70) return RiskLevel.warning;
    if (utilization >= 50) return RiskLevel.moderate;
    return RiskLevel.low;
  }

  // ---------------------------------------------------------------------------
  // Summary
  // ---------------------------------------------------------------------------
  String buildSummary(FinancialContext context, FinancialSnapshot snapshot,
      SalaryForecast forecast, RiskLevel risk) {
    final currency = context.currencyCode;
    final buffer = StringBuffer()
      ..write('Income ${_money(snapshot.totalIncomeMinor, currency)}, '
          'expenses ${_money(snapshot.totalExpensesMinor, currency)}, '
          'available ${_money(snapshot.availableBalanceMinor, currency)}. ');
    if (forecast.hasEnoughData) {
      buffer.write('At ${_money(forecast.averageDailySpendingMinor, currency)}/day your '
          'balance is projected to be ${_money(forecast.projectedEndBalanceMinor, currency)} '
          'by next salary. ');
      if (forecast.predictedDepletionDate != null) {
        buffer.write(
            'Estimated depletion: ${_formatDate(forecast.predictedDepletionDate!)}. ');
      }
    } else {
      buffer.write('Not enough history for a reliable forecast yet. ');
    }
    buffer.write('Risk level: ${risk.label}.');
    return buffer.toString();
  }

  // ---------------------------------------------------------------------------
  // Chatbot (grounded in the same snapshot/forecast)
  // ---------------------------------------------------------------------------
  String answerQuestion(
    String question,
    FinancialContext context,
    FinancialAnalysisResult analysis,
  ) {
    final q = question.toLowerCase();
    final snapshot = analysis.snapshot;
    final forecast = analysis.forecast;
    final currency = context.currencyCode;

    bool matches(List<String> terms) => terms.any(q.contains);

    if (matches(['how much money', 'balance', 'do i have'])) {
      return 'Your available balance this month is '
          '${_money(snapshot.availableBalanceMinor, currency)} '
          '(income ${_money(snapshot.totalIncomeMinor, currency)}, '
          'expenses ${_money(snapshot.totalExpensesMinor, currency)}, '
          'savings ${_money(snapshot.totalSavingsMinor, currency)}).';
    }
    if (matches(['spent this month', 'how much did i spend', 'expenses this month'])) {
      return 'You have spent ${_money(snapshot.totalExpensesMinor, currency)} so far this month.';
    }
    if (matches(['biggest expense', 'top expense', 'largest expense'])) {
      final expenses = _expensesThisMonth(context);
      if (expenses.isEmpty) return 'You have no expenses recorded this month yet.';
      final byCategory = <String, int>{};
      for (final e in expenses) {
        byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amountMinor;
      }
      final top = byCategory.entries.reduce((a, b) => a.value >= b.value ? a : b);
      return 'Your biggest expense category is ${top.key} at '
          '${_money(top.value, currency)}.';
    }
    if (matches(['how much should i save', 'save', 'savings'])) {
      final target = snapshot.totalIncomeMinor * 20 ~/ 100;
      return 'A common guideline is 20% of income: '
          '${_money(target, currency)} this month. You have saved '
          '${_money(snapshot.totalSavingsMinor, currency)}.';
    }
    if (matches(['can i afford', 'afford'])) {
      return 'With ${_money(snapshot.availableBalanceMinor, currency)} available and about '
          '${_money(forecast.averageDailySpendingMinor, currency)}/day average spending, '
          'only buy if it leaves enough for essentials until your next salary.';
    }
    if (matches(['run out', 'depletion', 'last', 'when will my salary', 'shortage'])) {
      if (!forecast.hasEnoughData) {
        return 'I need at least a few days of spending history to forecast that. '
            'Keep recording transactions and ask again.';
      }
      final depletion = forecast.predictedDepletionDate;
      return 'At ${_money(forecast.averageDailySpendingMinor, currency)}/day your balance '
          'may last until ${depletion == null ? 'your next salary' : _formatDate(depletion)}, '
          'with ${forecast.remainingDaysUntilSalary} days until your salary. '
          'This is a forecast based on past spending.';
    }
    if (matches(['why did my expenses increase', 'compare', 'last month'])) {
      return 'This month you spent ${_money(snapshot.totalExpensesMinor, currency)}. '
          'Open Analytics to compare with last month by category.';
    }
    if (matches(['what should i reduce', 'reduce', 'recommend'])) {
      if (analysis.recommendations.isEmpty) {
        return 'No urgent reductions found. Keep tracking your expenses.';
      }
      final top = analysis.recommendations.first;
      return '${top.title}: ${top.message}';
    }
    if (matches(['how much money will remain', 'end of the month', 'remaining'])) {
      return 'Projected balance at your next salary: '
          '${_money(forecast.projectedEndBalanceMinor, currency)}.';
    }
    return 'I can answer questions about your balance, spending, biggest expense, '
        'savings, affordability and when your salary may run out - based only on '
        'your recorded data. Try: "How much money do I have?"';
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  List<ExpenseEntry> _expensesThisMonth(FinancialContext context) => context.expenses
      .where((e) => e.date.year == context.now.year && e.date.month == context.now.month)
      .toList();

  List<IncomeEntry> _incomesThisMonth(FinancialContext context) => context.incomes
      .where((e) => e.date.year == context.now.year && e.date.month == context.now.month)
      .toList();

  List<SavingEntry> _savingsThisMonth(FinancialContext context) => context.savings
      .where((e) => e.date.year == context.now.year && e.date.month == context.now.month)
      .toList();

  /// Number of days covered by history (first record to today).
  int _historyDays(FinancialContext context) {
    final dates = <DateTime>[
      ...context.expenses.map((e) => e.date),
      ...context.incomes.map((e) => e.date),
    ];
    if (dates.isEmpty) return 0;
    final first = dates.reduce((a, b) => a.isBefore(b) ? a : b);
    return math.max(1, _dateOnly(context.now).difference(_dateOnly(first)).inDays + 1);
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Formats minor units without importing UI utilities (keeps the engine pure).
  String _money(int minorUnits, String currency) {
    final negative = minorUnits < 0;
    final abs = minorUnits.abs();
    final major = abs ~/ 100;
    final minor = (abs % 100).toString().padLeft(2, '0');
    final grouped = major.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '${negative ? '-' : ''}$grouped.$minor $currency';
  }
}
