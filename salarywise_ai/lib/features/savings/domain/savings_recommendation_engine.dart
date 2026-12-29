import 'dart:math' as math;

import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_calculator.dart';

/// A savings strategy recommendation with a human-readable explanation.
class SavingsRecommendation {
  /// Stable identifier for dismissal/persistence.
  final String id;

  /// Strategy identifier, e.g. "50/30/20", "food_increase", "recurring_review".
  final String strategy;

  /// Short headline, e.g. "Try 50/30/20 budgeting".
  final String title;

  /// Recommended amount / estimated possible savings.
  final Money amount;

  /// Period label for [amount], e.g. "per month".
  final String periodLabel;

  /// Why the AI recommends this, grounded in real records.
  final String explanation;

  /// Actual financial data supporting this recommendation.
  final String evidence;

  /// Recommended action label for UI.
  final String actionLabel;

  /// Confidence level: High, Medium, or Low.
  final String confidenceLevel;

  /// Time period used for analysis.
  final String analysisPeriod;

  /// Whether the user can dismiss this recommendation.
  final bool dismissible;

  /// Priority: lower is more important.
  final int priority;

  const SavingsRecommendation({
    String? id,
    required this.strategy,
    required this.title,
    required this.amount,
    required this.periodLabel,
    required this.explanation,
    this.evidence = '',
    this.actionLabel = 'Review',
    this.confidenceLevel = 'Medium',
    this.analysisPeriod = 'Current month',
    this.dismissible = true,
    required this.priority,
  }) : id = id ?? strategy;
}

/// Personalized savings assistant.
///
/// All recommendations derive from real income/expense/savings records and
/// never suggest saving money needed for essential obligations.
class SavingsRecommendationEngine {
  SavingsRecommendationEngine._();

  /// Generate recommendations.
  static List<SavingsRecommendation> recommend({
    required List<IncomeData> income,
    required List<Expense> expenses,
    required List<Saving> savings,
    required List<ExpenseCategory> categories,
    required List<SavingsGoal> goals,
    required String currency,
    required DateTime now,
    required int monthlySavingsTarget,
  }) {
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0);
    final prevMonthStart = DateTime(now.year, now.month - 1, 1);
    final prevMonthEnd = DateTime(now.year, now.month, 0);

    final monthIncome = income
        .where((i) =>
            !i.date.isBefore(monthStart) && !i.date.isAfter(monthEnd))
        .fold<int>(0, (s, i) => s + i.amount);
    final monthExpensesList = expenses
        .where((e) =>
            !e.date.isBefore(monthStart) && !e.date.isAfter(monthEnd))
        .toList();
    final monthExpenses =
        monthExpensesList.fold<int>(0, (s, e) => s + e.amount);
    final prevMonthExpensesList = expenses
        .where((e) =>
            !e.date.isBefore(prevMonthStart) && !e.date.isAfter(prevMonthEnd))
        .toList();
    final monthSavings = savings
        .where((s) =>
            !s.date.isBefore(monthStart) && !s.date.isAfter(monthEnd))
        .fold<int>(0, (s, item) => s + item.amount);

    if (monthIncome <= 0) {
      // No income data: nothing responsible to recommend yet.
      return const [];
    }

    final categoryById = {for (final c in categories) c.id: c};

    // Essential obligations = essential category spend this month.
    int essentialMinor = 0;
    final spendByCategory = <String, int>{};
    for (final e in monthExpensesList) {
      final name = categoryById[e.categoryId]?.name ?? 'Other';
      spendByCategory[name] = (spendByCategory[name] ?? 0) + e.amount;
      if (FinancialCalculator.isEssentialCategory(name.toLowerCase())) {
        essentialMinor += e.amount;
      }
    }
    final prevSpendByCategory = <String, int>{};
    for (final e in prevMonthExpensesList) {
      final name = categoryById[e.categoryId]?.name ?? 'Other';
      prevSpendByCategory[name] = (prevSpendByCategory[name] ?? 0) + e.amount;
    }

    // Never recommend saving money the user does not actually have.
    final netAvailable = math.max(0, monthIncome - monthExpenses);
    final responsibleMax =
        math.min(netAvailable, math.max(0, monthIncome - essentialMinor));

    final recommendations = <SavingsRecommendation>[];
    final currentMonthLabel = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    // 1. Food spending increase compared with previous month.
    int currentFood = 0;
    int prevFood = 0;
    for (final entry in spendByCategory.entries) {
      if (entry.key.toLowerCase().contains('food')) currentFood += entry.value;
    }
    for (final entry in prevSpendByCategory.entries) {
      if (entry.key.toLowerCase().contains('food')) prevFood += entry.value;
    }
    if (prevFood > 0 && currentFood > (prevFood * 1.15).round()) {
      final diff = currentFood - prevFood;
      final pct = ((diff / prevFood) * 100).round();
      recommendations.add(SavingsRecommendation(
        id: 'food_increase',
        strategy: 'food_increase',
        title: 'Food spending increased',
        amount: Money.fromMinor(diff ~/ 2, currency),
        periodLabel: 'potential monthly savings',
        explanation:
            'Your food spending increased compared with your previous month. Consider setting a weekly food budget.',
        evidence:
            'This month: ${_fmt(currentFood, currency)} vs last month: ${_fmt(prevFood, currency)} (+$pct%).',
        actionLabel: 'Set food budget',
        confidenceLevel: 'High',
        analysisPeriod: 'Current month vs previous month',
        priority: 0,
      ));
    }

    // 2. Recurring payments detected (without assuming all are unnecessary).
    final recurringExpenses =
        monthExpensesList.where((e) => e.isRecurring).toList();
    if (recurringExpenses.isNotEmpty) {
      final recurringTotal =
          recurringExpenses.fold<int>(0, (s, e) => s + e.amount);
      recommendations.add(SavingsRecommendation(
        id: 'recurring_review',
        strategy: 'recurring_review',
        title: 'Review recurring payments',
        amount: Money.fromMinor((recurringTotal * 0.2).round(), currency),
        periodLabel: 'est. reviewable',
        explanation:
            'You have recurring payments. Review which services you still use.',
        evidence:
            '${recurringExpenses.length} recurring payment(s) totaling ${_fmt(recurringTotal, currency)} this month.',
        actionLabel: 'Review transactions',
        confidenceLevel: 'Medium',
        analysisPeriod: currentMonthLabel,
        priority: 1,
      ));
    }

    // 3. High transportation spending (>= 20% of monthly expenses).
    int transportMinor = 0;
    for (final entry in spendByCategory.entries) {
      if (entry.key.toLowerCase().contains('transport')) {
        transportMinor += entry.value;
      }
    }
    if (monthExpenses > 0 && transportMinor * 5 >= monthExpenses) {
      final pct = ((transportMinor / monthExpenses) * 100).round();
      recommendations.add(SavingsRecommendation(
        id: 'high_transport',
        strategy: 'high_transport',
        title: 'High transportation spending',
        amount: Money.fromMinor((transportMinor * 0.15).round(), currency),
        periodLabel: 'potential monthly savings',
        explanation:
            'Transportation represents a significant portion of your monthly expenses. Consider planning trips together where practical.',
        evidence:
            '${_fmt(transportMinor, currency)} ($pct% of ${_fmt(monthExpenses, currency)} total expenses).',
        actionLabel: 'View transport spend',
        confidenceLevel: 'High',
        analysisPeriod: currentMonthLabel,
        priority: 1,
      ));
    }

    // 4. Low saving rate compared to target.
    final savingRatePct =
        monthIncome > 0 ? (monthSavings / monthIncome) * 100.0 : 0.0;
    if (responsibleMax > 0 &&
        ((monthlySavingsTarget > 0 && monthSavings < monthlySavingsTarget) ||
            savingRatePct < 10.0)) {
      final suggested = math.min(
        responsibleMax,
        monthlySavingsTarget > 0
            ? math.max(0, monthlySavingsTarget - monthSavings)
            : (monthIncome * 0.10).round(),
      );
      if (suggested > 0) {
        recommendations.add(SavingsRecommendation(
          id: 'low_savings_rate',
          strategy: 'low_savings_rate',
          title: 'Boost your saving rate',
          amount: Money.fromMinor(suggested, currency),
          periodLabel: 'per month',
          explanation:
              'Your current saving rate is below your selected target. Try setting aside a small fixed amount immediately after receiving income.',
          evidence:
              'Saved ${_fmt(monthSavings, currency)} (${savingRatePct.toStringAsFixed(1)}% of ${_fmt(monthIncome, currency)} income).',
          actionLabel: 'Set aside now',
          confidenceLevel: 'High',
          analysisPeriod: currentMonthLabel,
          priority: 1,
        ));
      }
    }

    // 5. High banking fees.
    int feeMinor = 0;
    int prevFeeMinor = 0;
    for (final entry in spendByCategory.entries) {
      final k = entry.key.toLowerCase();
      if (k.contains('fee') || k.contains('bank')) feeMinor += entry.value;
    }
    for (final entry in prevSpendByCategory.entries) {
      final k = entry.key.toLowerCase();
      if (k.contains('fee') || k.contains('bank')) prevFeeMinor += entry.value;
    }
    if (feeMinor > 0 &&
        (feeMinor > prevFeeMinor || feeMinor * 50 >= monthExpenses)) {
      recommendations.add(SavingsRecommendation(
        id: 'high_fees',
        strategy: 'high_fees',
        title: 'Transaction fees increased',
        amount: Money.fromMinor((feeMinor * 0.3).round(), currency),
        periodLabel: 'potential monthly savings',
        explanation:
            'Your transaction fees have increased. Review whether you can reduce unnecessary transfers.',
        evidence: prevFeeMinor > 0
            ? 'Fees this month: ${_fmt(feeMinor, currency)} vs last month: ${_fmt(prevFeeMinor, currency)}.'
            : 'Fees this month: ${_fmt(feeMinor, currency)}.',
        actionLabel: 'Review transfers',
        confidenceLevel: 'Medium',
        analysisPeriod: prevFeeMinor > 0 ? 'Current vs previous month' : currentMonthLabel,
        priority: 2,
      ));
    }

    // 6. Spending near monthly budget (>= 80% of income).
    if (monthExpenses * 10 >= monthIncome * 8) {
      final usedPct = ((monthExpenses / monthIncome) * 100).round();
      final optionalRemaining = math.max(0, monthExpenses - essentialMinor);
      recommendations.add(SavingsRecommendation(
        id: 'near_budget',
        strategy: 'near_budget',
        title: 'Spending near monthly budget',
        amount: Money.fromMinor((optionalRemaining * 0.2).round(), currency),
        periodLabel: 'optional spend to trim',
        explanation:
            'You have used most of your monthly spending budget. Consider reducing optional expenses for the remaining days.',
        evidence:
            'Spent ${_fmt(monthExpenses, currency)} ($usedPct% of ${_fmt(monthIncome, currency)} monthly income).',
        actionLabel: 'Review budgets',
        confidenceLevel: 'High',
        analysisPeriod: currentMonthLabel,
        priority: 0,
      ));
    }

    // A. 50/30/20 budgeting.
    final needsTarget = (monthIncome * 0.5).round();
    final wantsTarget = (monthIncome * 0.3).round();
    final savingsTarget = (monthIncome * 0.2).round();
    final wantsSpent = math.max(0, monthExpenses - essentialMinor);
    recommendations.add(SavingsRecommendation(
      strategy: '50/30/20',
      title: 'Try 50/30/20 budgeting',
      amount: Money.fromMinor(savingsTarget, currency),
      periodLabel: 'per month',
      explanation: 'With your income of ${_fmt(monthIncome, currency)}, '
          '50/30/20 means about ${_fmt(needsTarget, currency)} for needs, '
          '${_fmt(wantsTarget, currency)} for wants and '
          '${_fmt(savingsTarget, currency)} for savings and debt repayment. '
          'You have spent ${_fmt(wantsSpent, currency)} on non-essential items '
          'this month.',
      evidence:
          'Income: ${_fmt(monthIncome, currency)}, Non-essential spend: ${_fmt(wantsSpent, currency)}.',
      actionLabel: 'View budgets',
      confidenceLevel: 'Medium',
      analysisPeriod: currentMonthLabel,
      priority: 3,
    ));

    // B. Fixed monthly savings based on salary and essentials.
    final fixedRecommendation = math.min(
      responsibleMax,
      math.max(0, (responsibleMax * 0.3).round()),
    );
    recommendations.add(SavingsRecommendation(
      strategy: 'fixed',
      title: 'Set aside a fixed monthly amount',
      amount: Money.fromMinor(fixedRecommendation, currency),
      periodLabel: 'per month',
      explanation:
          'After covering your essential expenses (${_fmt(essentialMinor, currency)}), '
          'about ${_fmt(responsibleMax, currency)} of this month\'s income remains '
          'flexible. Saving ${_fmt(fixedRecommendation, currency)} keeps a buffer '
          'while leaving room for daily spending.',
      evidence:
          'Essential spend: ${_fmt(essentialMinor, currency)}, Flexible remainder: ${_fmt(responsibleMax, currency)}.',
      actionLabel: 'Save now',
      confidenceLevel: 'Medium',
      analysisPeriod: currentMonthLabel,
      priority: 2,
    ));

    // C. Daily savings.
    final daily = (fixedRecommendation / 30).round();
    recommendations.add(SavingsRecommendation(
      strategy: 'daily',
      title: 'Save a little every day',
      amount: Money.fromMinor(daily, currency),
      periodLabel: 'per day',
      explanation: 'Small daily amounts add up: ${_fmt(daily, currency)} a day '
          'is about ${_fmt(daily * 30, currency)} a month, close to your '
          'monthly target of ${_fmt(monthlySavingsTarget, currency)}.',
      evidence:
          'Recommended monthly savings: ${_fmt(fixedRecommendation, currency)} / 30 days.',
      actionLabel: 'Save daily',
      confidenceLevel: 'Medium',
      analysisPeriod: currentMonthLabel,
      priority: 5,
    ));

    // D. Weekly savings.
    final weekly = (fixedRecommendation / 4).round();
    recommendations.add(SavingsRecommendation(
      strategy: 'weekly',
      title: 'Save weekly instead of monthly',
      amount: Money.fromMinor(weekly, currency),
      periodLabel: 'per week',
      explanation: 'Weekly saving of ${_fmt(weekly, currency)} spreads the '
          'commitment across the month and is easier to keep when income is '
          'irregular.',
      evidence:
          'Recommended monthly savings: ${_fmt(fixedRecommendation, currency)} / 4 weeks.',
      actionLabel: 'Save weekly',
      confidenceLevel: 'Medium',
      analysisPeriod: currentMonthLabel,
      priority: 6,
    ));

    // E. Expense reduction: the largest non-essential category.
    String? topCategory;
    int topAmount = 0;
    for (final entry in spendByCategory.entries) {
      if (FinancialCalculator.isEssentialCategory(entry.key.toLowerCase())) {
        continue;
      }
      if (entry.value > topAmount) {
        topAmount = entry.value;
        topCategory = entry.key;
      }
    }
    if (topCategory != null && topAmount > 0) {
      final cut = (topAmount * 0.25).round();
      recommendations.add(SavingsRecommendation(
        strategy: 'expenseReduction',
        title: 'Trim $topCategory spending',
        amount: Money.fromMinor(cut, currency),
        periodLabel: 'per month',
        explanation:
            'Your $topCategory spending this month is ${_fmt(topAmount, currency)}. '
            'Cutting it by 25% (${_fmt(cut, currency)}) frees money for savings '
            'without touching rent, food or debt payments.',
        evidence:
            '$topCategory spend: ${_fmt(topAmount, currency)} in $currentMonthLabel.',
        actionLabel: 'Review category',
        confidenceLevel: 'High',
        analysisPeriod: currentMonthLabel,
        priority: 1,
      ));
    }

    // F. Emergency fund.
    final emergencyMonths = 3;
    final emergencyTarget = essentialMinor * emergencyMonths;
    final currentEmergency =
        goals.where((g) => g.title.toLowerCase().contains('emergency'));
    final emergencySaved = currentEmergency.fold<int>(
        0, (s, g) => s + g.currentAmount);
    recommendations.add(SavingsRecommendation(
      strategy: 'emergency',
      title: 'Build your emergency fund',
      amount: Money.fromMinor(emergencyTarget, currency),
      periodLabel: 'target',
      explanation: 'An emergency fund should cover 3 months of essential costs: '
          'about ${_fmt(emergencyTarget, currency)}. You currently have '
          '${_fmt(emergencySaved, currency)} saved${currentEmergency.isEmpty ? " (no emergency goal yet)" : ""}.',
      evidence:
          '3x monthly essentials (${_fmt(essentialMinor, currency)}) = ${_fmt(emergencyTarget, currency)}.',
      actionLabel: 'Create goal',
      confidenceLevel: 'Medium',
      analysisPeriod: currentMonthLabel,
      priority: 0,
    ));

    // G. Goal-based savings.
    for (final goal in goals.where((g) => g.status == 'active')) {
      final remaining = math.max(0, goal.targetAmount - goal.currentAmount);
      if (remaining == 0) continue;
      recommendations.add(SavingsRecommendation(
        strategy: 'goal',
        title: 'Continue saving for ${goal.title}',
        amount: Money.fromMinor(remaining, currency),
        periodLabel: 'remaining',
        explanation:
            'You have saved ${_fmt(goal.currentAmount, currency)} of '
            '${_fmt(goal.targetAmount, currency)} for ${goal.title} '
            '(${((goal.currentAmount / math.max(1, goal.targetAmount)) * 100).round()}%). '
            '${_fmt(remaining, currency)} to go.',
        evidence:
            'Goal progress: ${_fmt(goal.currentAmount, currency)} / ${_fmt(goal.targetAmount, currency)}.',
        actionLabel: 'Contribute',
        confidenceLevel: 'High',
        analysisPeriod: currentMonthLabel,
        priority: 4,
      ));
    }

    recommendations.sort((a, b) => a.priority.compareTo(b.priority));
    return recommendations;
  }

  static String _fmt(int minor, String currency) {
    return Money.fromMinor(minor, currency).toDisplayString(
        symbol: '', fractionDigits: 2);
  }
}
