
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
    final categoryInsights = analyzeCategories(context, snapshot);
    final essentialMinor = categoryInsights
        .where((c) => c.classification == ExpenseClassification.essential)
        .fold<int>(0, (s, c) => s + c.totalMinor);
    final discretionaryMinor = categoryInsights
        .where((c) => c.classification == ExpenseClassification.discretionary)
        .fold<int>(0, (s, c) => s + c.totalMinor);
    final savingsRate = snapshot.totalIncomeMinor > 0
        ? ((snapshot.totalSavingsMinor / snapshot.totalIncomeMinor) * 100.0)
            .clamp(0.0, 100.0)
        : 0.0;
    final risks = detectRisks(
      context,
      snapshot,
      forecast,
      anomalies,
      categoryInsights,
      essentialMinor,
      discretionaryMinor,
    );
    final riskScore = computeRiskScore(risks);
    final risk = assessRisk(context, snapshot, forecast);
    final recommendations = recommend(context, snapshot, forecast);
    final summary = buildSummary(context, snapshot, forecast, risk);
    return FinancialAnalysisResult(
      snapshot: snapshot,
      forecast: forecast,
      anomalies: anomalies,
      recommendations: recommendations,
      riskLevel: risk,
      summary: summary,
      riskScore: riskScore,
      risks: risks,
      categoryInsights: categoryInsights,
      essentialExpensesMinor: essentialMinor,
      discretionaryExpensesMinor: discretionaryMinor,
      savingsRatePercent: savingsRate,
    );
  }

  // ---------------------------------------------------------------------------
  // Snapshot: Confirmed Income - Confirmed Expenses - Net Savings
  // ---------------------------------------------------------------------------
  FinancialSnapshot buildSnapshot(FinancialContext context) {
    final cycleExpenses = _expensesInCycle(context);
    final cycleIncomes = _incomesInCycle(context);
    final cycleSavings = _savingsInCycle(context);

    final totalIncome = cycleIncomes.fold<int>(0, (sum, e) => sum + e.amountMinor);
    final totalExpenses = cycleExpenses.fold<int>(0, (sum, e) => sum + e.amountMinor);
    final totalSavings = cycleSavings.fold<int>(0, (sum, e) => sum + e.amountMinor);
    final balance = totalIncome - totalExpenses - totalSavings;

    final periodStart = activePeriodStart(context);
    final observedDays = math.max(
        1, _dateOnly(context.now).difference(periodStart).inDays + 1);
    final averageDaily = totalExpenses ~/ observedDays;

    final budgetBase = totalIncome > 0 ? totalIncome : context.salaryMinor;
    final utilization = budgetBase > 0
        ? (totalExpenses / budgetBase) * 100.0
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

  /// Start date (date-only) of the active salary period based on [context.salaryPaymentDay].
  DateTime activePeriodStart(FinancialContext context) {
    final today = _dateOnly(context.now);
    final payDay = context.salaryPaymentDay.clamp(1, 31);
    final candidate = DateTime(
      today.year,
      today.month,
      payDay.clamp(1, _daysInMonth(today.year, today.month)),
    );
    if (!candidate.isAfter(today)) return candidate;
    final prevMonth = DateTime(today.year, today.month - 1, 1);
    return DateTime(
      prevMonth.year,
      prevMonth.month,
      payDay.clamp(1, _daysInMonth(prevMonth.year, prevMonth.month)),
    );
  }

  /// Stable period identifier (YYYY-MM-DD) for deduplication keys.
  String activePeriodId(FinancialContext context) =>
      _formatDate(activePeriodStart(context));

  // ---------------------------------------------------------------------------
  // Salary forecasting
  // ---------------------------------------------------------------------------
  SalaryForecast forecastSalary(FinancialContext context, FinancialSnapshot snapshot) {
    final periodStart = activePeriodStart(context);
    final observedDays = math.max(
        1, _dateOnly(context.now).difference(periodStart).inDays + 1);
    final variableTotal = _expensesInCycle(context)
        .where((e) => !e.recurring)
        .fold<int>(0, (sum, e) => sum + e.amountMinor);
    final avgDaily = variableTotal > 0
        ? variableTotal ~/ observedDays
        : snapshot.averageDailySpendingMinor;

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

      final todaySpend = records
          .where((r) => _sameDay(r.date, context.now))
          .fold<int>(0, (sum, r) => sum + r.amountMinor);
      if (todaySpend <= 0) continue;

      final priorTotal = records
          .where((r) => !_sameDay(r.date, context.now) && !r.date.isAfter(context.now))
          .fold<int>(0, (sum, r) => sum + r.amountMinor);
      final priorDays = math.max(1, observedDays - 1);
      final averageDaily = priorTotal ~/ priorDays;
      if (averageDaily <= 0) continue;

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

    if (snapshot.isCritical10Percent && snapshot.availableBalanceMinor >= 0) {
      recommendations.add(FinancialRecommendation(
        type: 'CRITICAL_LOW_BALANCE_10',
        title: 'Critical: Less than 10% income remaining',
        message: 'Your remaining balance is ${_money(snapshot.availableBalanceMinor, currency)} '
            '(${snapshot.remainingIncomePercent.toStringAsFixed(1)}% of confirmed income). '
            'Stop non-essential purchases and reserve remaining funds for essentials.',
        amountMinor: snapshot.availableBalanceMinor,
        priority: 'CRITICAL',
      ));
    }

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

    // Safe daily spending limit
    if (snapshot.availableBalanceMinor > 0 && forecast.remainingDaysUntilSalary > 0) {
      final safeDaily = snapshot.availableBalanceMinor ~/ forecast.remainingDaysUntilSalary;
      recommendations.add(FinancialRecommendation(
        type: 'SAFE_DAILY_LIMIT',
        title: 'Safe daily spending limit',
        message: 'Keep daily spending around ${_money(safeDaily, currency)}/day over the '
            'next ${forecast.remainingDaysUntilSalary} days to last until your next salary.',
        amountMinor: safeDaily,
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
    if (snapshot.isCritical10Percent) return RiskLevel.critical;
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

    if (matches(['percent', '%', 'ratio', 'how much of my salary'])) {
      if (snapshot.totalIncomeMinor <= 0) {
        return 'No confirmed income has been recorded in this salary cycle yet.';
      }
      final spentPct =
          (snapshot.totalExpensesMinor / snapshot.totalIncomeMinor * 100).clamp(0, 999);
      return 'You have spent ${spentPct.toStringAsFixed(1)}% of your confirmed cycle income '
          '(${_money(snapshot.totalExpensesMinor, currency)} of '
          '${_money(snapshot.totalIncomeMinor, currency)}), with '
          '${snapshot.remainingIncomePercent.toStringAsFixed(1)}% remaining.';
    }
    if (matches(['low balance', '10%', 'critical', 'alert', 'risk'])) {
      if (snapshot.isCritical10Percent) {
        return 'CRITICAL: Your available balance (${_money(snapshot.availableBalanceMinor, currency)}) '
            'is ${snapshot.remainingIncomePercent.toStringAsFixed(1)}% of your confirmed cycle income '
            '(below the 10% threshold). Pause non-essential spending until your next salary.';
      }
      return 'Your remaining balance is ${snapshot.remainingIncomePercent.toStringAsFixed(1)}% '
          'of confirmed cycle income (${_money(snapshot.availableBalanceMinor, currency)}). '
          'Current risk level: ${analysis.riskLevel.label}.';
    }
    if (matches(['how much money', 'balance', 'do i have'])) {
      return 'Your available balance this cycle is '
          '${_money(snapshot.availableBalanceMinor, currency)} '
          '(income ${_money(snapshot.totalIncomeMinor, currency)}, '
          'expenses ${_money(snapshot.totalExpensesMinor, currency)}, '
          'savings ${_money(snapshot.totalSavingsMinor, currency)}).';
    }
    if (matches(['spent this month', 'how much did i spend', 'expenses this month'])) {
      return 'You have spent ${_money(snapshot.totalExpensesMinor, currency)} so far this cycle.';
    }
    if (matches(['biggest expense', 'top expense', 'largest expense'])) {
      final expenses = _expensesInCycle(context);
      if (expenses.isEmpty) return 'You have no expenses recorded this cycle yet.';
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
          '${_money(target, currency)} this cycle. You have saved '
          '${_money(snapshot.totalSavingsMinor, currency)}.';
    }
    if (matches(['can i afford', 'afford'])) {
      final parsed = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(q);
      if (parsed == null) {
        return 'With ${_money(snapshot.availableBalanceMinor, currency)} available and about '
            '${_money(forecast.averageDailySpendingMinor, currency)}/day average spending, '
            'include an amount (e.g. "Can I afford ETB 3000?") for an exact verdict.';
      }
      final rawAmount = double.tryParse(parsed.group(1)!.replaceAll(',', '')) ?? 0;
      final itemMinor = (rawAmount * 100).round();
      if (snapshot.totalIncomeMinor <= 0 && snapshot.availableBalanceMinor <= 0) {
        return 'Insufficient data to determine affordability: no confirmed income or balance is recorded yet.';
      }
      final postPurchase = snapshot.availableBalanceMinor - itemMinor;
      final projectedAfter = forecast.hasEnoughData
          ? forecast.projectedEndBalanceMinor - itemMinor
          : postPurchase;
      if (postPurchase < 0 || projectedAfter < 0) {
        return 'Not recommended under the current financial conditions: spending '
            '${_money(itemMinor, currency)} leaves ${_money(postPurchase, currency)} now '
            'and a projected ${_money(projectedAfter, currency)} before payday '
            '(${forecast.remainingDaysUntilSalary} days left).';
      }
      if (snapshot.totalIncomeMinor > 0 && postPurchase * 10 <= snapshot.totalIncomeMinor) {
        return 'Affordable only if other spending is reduced: spending '
            '${_money(itemMinor, currency)} would drop your available balance to '
            '${_money(postPurchase, currency)} (at or below the 10% safety threshold).';
      }
      return 'Affordable within the current plan: after spending '
          '${_money(itemMinor, currency)}, you will have '
          '${_money(postPurchase, currency)} available and an estimated '
          '${_money(projectedAfter, currency)} at payday (${forecast.remainingDaysUntilSalary} days left).';
    }
    if (matches(['why is my financial risk', 'risk score', 'financial health', 'risk'])) {
      if (analysis.risks.isEmpty) {
        return 'Your financial risk score is ${analysis.riskScore}/100 (${analysis.riskLevel.label}). No major risks detected.';
      }
      final top = analysis.risks.first;
      return 'Your financial risk score is ${analysis.riskScore}/100 (${analysis.riskLevel.label}). '
          'Primary factor: ${top.riskName} — ${top.evidence} ${top.recommendedAction}';
    }
    if (matches(['run out', 'depletion', 'last', 'when will my salary', 'shortage'])) {
      if (snapshot.availableBalanceMinor <= 0) {
        return 'Your spendable balance is already depleted (${_money(snapshot.availableBalanceMinor, currency)}), '
            'with ${forecast.remainingDaysUntilSalary} days until your next salary.';
      }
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
  // Category Analysis & Financial Risk Engine (0-100 deterministic score)
  // ---------------------------------------------------------------------------
  ExpenseClassification classifyCategory(String category) {
    final c = category.toLowerCase();
    if (c.contains('rent') ||
        c.contains('housing') ||
        c.contains('util') ||
        c.contains('electric') ||
        c.contains('water') ||
        c.contains('health') ||
        c.contains('medical') ||
        c.contains('education') ||
        c.contains('debt')) {
      return ExpenseClassification.essential;
    }
    if (c.contains('food') ||
        c.contains('grocer') ||
        c.contains('transport') ||
        c.contains('internet') ||
        c.contains('mobile') ||
        c.contains('family')) {
      return ExpenseClassification.adjustable;
    }
    if (c.contains('entertain') ||
        c.contains('shop') ||
        c.contains('cloth') ||
        c.contains('subscri') ||
        c.contains('personal')) {
      return ExpenseClassification.discretionary;
    }
    return ExpenseClassification.uncertain;
  }

  List<CategoryInsight> analyzeCategories(
      FinancialContext context, FinancialSnapshot snapshot) {
    final cycleStart = activePeriodStart(context);
    final prevStart = DateTime(cycleStart.year, cycleStart.month - 1, cycleStart.day);
    final prevEnd = cycleStart.subtract(const Duration(days: 1));
    final today = _dateOnly(context.now);
    final daysElapsed = math.max(1, today.difference(cycleStart).inDays + 1);
    final weeksElapsed = math.max(1.0, daysElapsed / 7.0);

    final currentByCat = <String, int>{};
    for (final e in _expensesInCycle(context)) {
      currentByCat[e.category] = (currentByCat[e.category] ?? 0) + e.amountMinor;
    }
    final prevByCat = <String, int>{};
    for (final e in context.expenses) {
      final d = _dateOnly(e.date);
      if (!d.isBefore(prevStart) && !d.isAfter(prevEnd)) {
        prevByCat[e.category] = (prevByCat[e.category] ?? 0) + e.amountMinor;
      }
    }

    final insights = <CategoryInsight>[];
    for (final entry in currentByCat.entries) {
      final prev = prevByCat[entry.key] ?? 0;
      final changePct =
          prev > 0 ? ((entry.value - prev) / prev) * 100.0 : 0.0;
      final pctOfExpenses = snapshot.totalExpensesMinor > 0
          ? (entry.value / snapshot.totalExpensesMinor) * 100.0
          : 0.0;
      insights.add(CategoryInsight(
        category: entry.key,
        totalMinor: entry.value,
        weeklyAverageMinor: (entry.value / weeksElapsed).round(),
        dailyAverageMinor: entry.value ~/ daysElapsed,
        percentOfExpenses: pctOfExpenses,
        previousCycleMinor: prev,
        changePercent: changePct,
        classification: classifyCategory(entry.key),
      ));
    }
    insights.sort((a, b) => b.totalMinor.compareTo(a.totalMinor));
    return insights;
  }

  List<FinancialRiskItem> detectRisks(
    FinancialContext context,
    FinancialSnapshot snapshot,
    SalaryForecast forecast,
    List<SpendingAnomaly> anomalies,
    List<CategoryInsight> categories,
    int essentialMinor,
    int discretionaryMinor,
  ) {
    final risks = <FinancialRiskItem>[];
    final currency = context.currencyCode;
    final now = context.now;

    if (snapshot.availableBalanceMinor < 0) {
      risks.add(FinancialRiskItem(
        riskName: 'Negative spendable balance',
        level: RiskLevel.critical,
        scoreContribution: 35,
        evidence:
            'Spendable balance is ${_money(snapshot.availableBalanceMinor, currency)}.',
        affectedMetric: 'Available Balance',
        consequence: 'Expenses and savings exceed confirmed cycle income.',
        recommendedAction: 'Halt non-essential spending immediately.',
        estimatedImpact: 'Prevents further deficit before payday.',
        confidence: 0.95,
        detectedAt: now,
      ));
    } else if (snapshot.isCritical10Percent) {
      risks.add(FinancialRiskItem(
        riskName: 'Low-balance risk (<= 10%)',
        level: RiskLevel.critical,
        scoreContribution: 30,
        evidence:
            'Only ${_money(snapshot.availableBalanceMinor, currency)} (${snapshot.remainingIncomePercent.toStringAsFixed(1)}%) of confirmed income remains.',
        affectedMetric: 'Remaining Income %',
        consequence: 'High likelihood of running out of cash before payday.',
        recommendedAction: 'Reserve remaining funds strictly for essentials.',
        estimatedImpact: 'Protects remaining balance until salary arrives.',
        confidence: 0.95,
        detectedAt: now,
      ));
    }

    if (forecast.hasEnoughData && forecast.projectedEndBalanceMinor < 0) {
      risks.add(FinancialRiskItem(
        riskName: 'Salary depletion risk',
        level: RiskLevel.high,
        scoreContribution: 25,
        evidence:
            'At ${_money(forecast.averageDailySpendingMinor, currency)}/day, projected payday balance is ${_money(forecast.projectedEndBalanceMinor, currency)}.',
        affectedMetric: 'Projected Payday Balance',
        consequence: 'Balance may deplete before your next salary date.',
        recommendedAction:
            'Cap daily discretionary spending for the next ${forecast.remainingDaysUntilSalary} days.',
        estimatedImpact:
            'Reduces shortfall of ${_money(-forecast.projectedEndBalanceMinor, currency)}.',
        confidence: forecast.confidence,
        detectedAt: now,
      ));
    }

    if (snapshot.budgetUtilizationPercent >= 85) {
      risks.add(FinancialRiskItem(
        riskName: 'Budget overrun risk',
        level: snapshot.budgetUtilizationPercent >= 95
            ? RiskLevel.critical
            : RiskLevel.warning,
        scoreContribution: snapshot.budgetUtilizationPercent >= 95 ? 20 : 12,
        evidence:
            '${snapshot.budgetUtilizationPercent.toStringAsFixed(0)}% of cycle budget/income is already spent.',
        affectedMetric: 'Budget Utilization',
        consequence: 'Category limits may be exceeded before cycle end.',
        recommendedAction: 'Freeze adjustable categories until next payday.',
        estimatedImpact: 'Keeps total spending within cycle limits.',
        confidence: 0.9,
        detectedAt: now,
      ));
    }

    if (snapshot.totalExpensesMinor > 0 &&
        discretionaryMinor * 100 > snapshot.totalExpensesMinor * 35) {
      final share = (discretionaryMinor / snapshot.totalExpensesMinor) * 100.0;
      risks.add(FinancialRiskItem(
        riskName: 'Excessive discretionary spending',
        level: RiskLevel.moderate,
        scoreContribution: 12,
        evidence:
            'Discretionary categories total ${_money(discretionaryMinor, currency)} (${share.toStringAsFixed(0)}% of expenses).',
        affectedMetric: 'Discretionary Share',
        consequence: 'Reduces capacity for emergency and goal savings.',
        recommendedAction: 'Trim entertainment/shopping by 15-20%.',
        estimatedImpact:
            'Frees ~${_money(discretionaryMinor * 15 ~/ 100, currency)}/cycle.',
        confidence: 0.85,
        detectedAt: now,
      ));
    }

    if (snapshot.totalIncomeMinor > 0 &&
        snapshot.totalSavingsMinor < essentialMinor) {
      risks.add(FinancialRiskItem(
        riskName: 'Insufficient emergency savings',
        level: RiskLevel.moderate,
        scoreContribution: 10,
        evidence:
            'Cycle savings (${_money(snapshot.totalSavingsMinor, currency)}) are below essential expenses (${_money(essentialMinor, currency)}).',
        affectedMetric: 'Emergency Reserve',
        consequence: 'Limited buffer against unexpected bills.',
        recommendedAction: 'Automate a small pay-yourself-first transfer.',
        estimatedImpact: 'Gradually builds a 1-3 month safety reserve.',
        confidence: 0.8,
        detectedAt: now,
      ));
    }

    if (anomalies.isNotEmpty) {
      final top = anomalies.first;
      risks.add(FinancialRiskItem(
        riskName: 'Unusual spending spike',
        level: RiskLevel.warning,
        scoreContribution: 10,
        evidence: top.message,
        affectedMetric: top.category,
        consequence: 'Spikes accelerate salary depletion.',
        recommendedAction: 'Review recent ${top.category} transactions.',
        estimatedImpact: 'Prevents repeated convenience overspending.',
        confidence: 0.8,
        detectedAt: now,
      ));
    }

    risks.sort((a, b) => b.scoreContribution.compareTo(a.scoreContribution));
    return risks;
  }

  int computeRiskScore(List<FinancialRiskItem> risks) {
    final total = risks.fold<int>(0, (sum, r) => sum + r.scoreContribution);
    return total.clamp(0, 100);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  List<ExpenseEntry> _expensesInCycle(FinancialContext context) {
    final start = activePeriodStart(context);
    final end = _dateOnly(context.now);
    return context.expenses.where((e) {
      final d = _dateOnly(e.date);
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  List<IncomeEntry> _incomesInCycle(FinancialContext context) {
    final start = activePeriodStart(context);
    final end = _dateOnly(context.now);
    return context.incomes.where((i) {
      if (i.status != 'received') return false;
      final d = _dateOnly(i.date);
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  List<SavingEntry> _savingsInCycle(FinancialContext context) {
    final start = activePeriodStart(context);
    final end = _dateOnly(context.now);
    return context.savings.where((s) {
      final d = _dateOnly(s.date);
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  List<ExpenseEntry> _expensesThisMonth(FinancialContext context) =>
      _expensesInCycle(context);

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
