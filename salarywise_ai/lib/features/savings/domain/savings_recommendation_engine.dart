import 'dart:math' as math;

import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_calculator.dart';

/// A savings strategy recommendation with a human-readable explanation.
class SavingsRecommendation {
  /// Strategy identifier, e.g. "50/30/20".
  final String strategy;

  /// Short headline, e.g. "Try 50/30/20 budgeting".
  final String title;

  /// Recommended amount (monthly / weekly / daily depending on strategy).
  final Money amount;

  /// Period label for [amount], e.g. "per month".
  final String periodLabel;

  /// Why the AI recommends this, grounded in real records.
  final String explanation;

  /// Priority: lower is more important.
  final int priority;

  const SavingsRecommendation({
    required this.strategy,
    required this.title,
    required this.amount,
    required this.periodLabel,
    required this.explanation,
    required this.priority,
  });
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

    final monthIncome = income
        .where((i) =>
            !i.date.isBefore(monthStart) && !i.date.isAfter(monthEnd))
        .fold<int>(0, (s, i) => s + i.amount);
    final monthExpenses = expenses
        .where((e) =>
            !e.date.isBefore(monthStart) && !e.date.isAfter(monthEnd))
        .fold<int>(0, (s, e) => s + e.amount);

    if (monthIncome <= 0) {
      // No income data: nothing responsible to recommend yet.
      return const [];
    }

    final categoryById = {for (final c in categories) c.id: c};

    // Essential obligations = essential category spend this month.
    int essentialMinor = 0;
    final spendByCategory = <String, int>{};
    for (final e in expenses.where((e) =>
        !e.date.isBefore(monthStart) && !e.date.isAfter(monthEnd))) {
      final name = categoryById[e.categoryId]?.name ?? 'Other';
      spendByCategory[name] = (spendByCategory[name] ?? 0) + e.amount;
      if (FinancialCalculator.isEssentialCategory(name.toLowerCase())) {
        essentialMinor += e.amount;
      }
    }

    // The maximum amount that can responsibly be saved: income minus
    // essential obligations (never recommend saving rent/food/debt money).
    final responsibleMax = math.max(0, monthIncome - essentialMinor);

    final recommendations = <SavingsRecommendation>[];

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
