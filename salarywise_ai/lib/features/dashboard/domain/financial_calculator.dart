import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/database/salarywise_database.dart';
import 'package:salarywise_ai/core/utils/currency_utils.dart';
import 'package:salarywise_ai/core/utils/money.dart';
import 'package:salarywise_ai/features/dashboard/domain/financial_summary.dart';

/// Pure financial calculations over real database records.
///
/// All amounts are integer minor units; no floating point is used for
/// accounting.
class FinancialCalculator {
  FinancialCalculator._();

  /// Fixed expense category names considered essential obligations.
  static const Set<String> essentialCategoryNames = {
    'house rent',
    'electricity',
    'water',
    'internet',
    'healthcare',
    'debt payments',
    'education',
  };

  /// Compute the financial summary for [periodStart]..[periodEnd].
  static FinancialSummary summarize({
    required List<IncomeData> income,
    required List<Expense> expenses,
    required List<Saving> savings,
    required List<ExpenseCategory> categories,
    required DateTime periodStart,
    required DateTime periodEnd,
    required String currency,
    required int monthlySavingsTarget,
    required DateTime now,
    int configuredSalaryMinor = 0,
  }) {
    final inPeriodIncome = income.where(
        (i) => !i.date.isBefore(periodStart) && !i.date.isAfter(periodEnd));
    final inPeriodExpenses = expenses.where(
        (e) => !e.date.isBefore(periodStart) && !e.date.isAfter(periodEnd));
    final inPeriodSavings = savings.where(
        (s) => !s.date.isBefore(periodStart) && !s.date.isAfter(periodEnd));

    int totalIncomeMinor = inPeriodIncome.fold<int>(
        0, (sum, i) => sum + i.amount);

    // The configured salary counts as monthly income unless the user has
    // already recorded a salary payment for this period (no double counting).
    final hasSalaryRecord =
        inPeriodIncome.any((i) => i.incomeType == 'salary');
    if (!hasSalaryRecord && configuredSalaryMinor > 0) {
      totalIncomeMinor += configuredSalaryMinor;
    }
    final totalExpensesMinor = inPeriodExpenses.fold<int>(
        0, (sum, e) => sum + e.amount);
    final allocatedSavingsMinor = inPeriodSavings.fold<int>(
        0, (sum, s) => sum + s.amount);

    final categoryById = {for (final c in categories) c.id: c};
    int fixedMinor = 0;
    int variableMinor = 0;
    for (final e in inPeriodExpenses) {
      final category = categoryById[e.categoryId];
      final name = category?.name.toLowerCase() ?? '';
      if (isEssentialCategory(name)) {
        fixedMinor += e.amount;
      } else {
        variableMinor += e.amount;
      }
    }

    final availableMinor =
        totalIncomeMinor - totalExpensesMinor - allocatedSavingsMinor;
    final remainingBudgetMinor = totalIncomeMinor - totalExpensesMinor;

    final savingsProgress = monthlySavingsTarget <= 0
        ? 0
        : ((allocatedSavingsMinor / monthlySavingsTarget) * 100).round();

    final daysInPeriod =
        periodEnd.difference(periodStart).inDays + 1;
    final clampedNow = now.isAfter(periodEnd)
        ? periodEnd
        : (now.isBefore(periodStart) ? periodStart : now);
    final daysElapsed = clampedNow.difference(periodStart).inDays + 1;
    final daysRemaining = (daysInPeriod - daysElapsed).clamp(0, daysInPeriod);

    final health = assessHealth(
      totalIncomeMinor: totalIncomeMinor,
      totalExpensesMinor: totalExpensesMinor,
      allocatedSavingsMinor: allocatedSavingsMinor,
      monthlySavingsTarget: monthlySavingsTarget,
      daysElapsed: daysElapsed,
      daysInPeriod: daysInPeriod,
      fixedExpensesMinor: fixedMinor,
    );

    return FinancialSummary(
      totalIncome: Money.fromMinor(totalIncomeMinor, currency),
      totalExpenses: Money.fromMinor(totalExpensesMinor, currency),
      allocatedSavings: Money.fromMinor(allocatedSavingsMinor, currency),
      availableBalance: Money.fromMinor(availableMinor, currency),
      remainingBudget: Money.fromMinor(remainingBudgetMinor, currency),
      savingsProgressPercent: savingsProgress,
      health: health,
      fixedExpenses: Money.fromMinor(fixedMinor, currency),
      variableExpenses: Money.fromMinor(variableMinor, currency),
      daysElapsed: daysElapsed,
      daysRemaining: daysRemaining,
    );
  }

  /// Whether a category is an essential obligation.
  static bool isEssentialCategory(String lowerCaseName) {
    return essentialCategoryNames.any((e) => lowerCaseName.contains(e)) ||
        lowerCaseName.contains('rent') ||
        lowerCaseName.contains('utility');
  }

  /// Assess financial health from real numbers.
  ///
  /// Considers spending ratio, pace vs. the period, savings progress, and
  /// fixed obligations.
  static FinancialHealthStatus assessHealth({
    required int totalIncomeMinor,
    required int totalExpensesMinor,
    required int allocatedSavingsMinor,
    required int monthlySavingsTarget,
    required int daysElapsed,
    required int daysInPeriod,
    required int fixedExpensesMinor,
  }) {
    if (totalIncomeMinor <= 0) {
      // No income recorded: health depends on whether anything was spent.
      return totalExpensesMinor > 0
          ? FinancialHealthStatus.warning
          : FinancialHealthStatus.moderate;
    }

    final ratio = totalExpensesMinor / totalIncomeMinor;

    // Spending pace: how much of the period has passed vs. how much of the
    // budget has been consumed.
    final timeProgress = daysInPeriod == 0 ? 1.0 : daysElapsed / daysInPeriod;
    final overPace = ratio - timeProgress;

    // Savings progress factor.
    final savingsRatio = monthlySavingsTarget <= 0
        ? 1.0
        : (allocatedSavingsMinor / monthlySavingsTarget).clamp(0.0, 1.0);

    // Essential obligations consumed share of income.
    final fixedRatio = fixedExpensesMinor / totalIncomeMinor;

    if (ratio >= 1.0 || fixedRatio >= 0.8) {
      return FinancialHealthStatus.critical;
    }
    if (ratio >= 0.95 || overPace > 0.3) {
      return FinancialHealthStatus.warning;
    }
    if (ratio >= 0.85 || overPace > 0.15 || savingsRatio < 0.25) {
      return FinancialHealthStatus.moderate;
    }
    if (ratio >= 0.6 || overPace > 0.05 || savingsRatio < 0.6) {
      return FinancialHealthStatus.good;
    }
    return FinancialHealthStatus.excellent;
  }

  /// Current calendar-month bounds.
  static (DateTime start, DateTime end) currentMonth(DateTime now) {
    return (
      AppDateFormatter.startOfMonth(now),
      AppDateFormatter.endOfMonth(now),
    );
  }
}
