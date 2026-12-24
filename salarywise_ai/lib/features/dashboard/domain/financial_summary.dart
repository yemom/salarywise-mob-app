import 'package:salarywise_ai/core/constants/app_constants.dart';
import 'package:salarywise_ai/core/utils/money.dart';

/// Aggregated financial snapshot for a period (usually the current month).
class FinancialSummary {
  /// Total income for the period (salary + additional income).
  final Money totalIncome;

  /// Total expenses for the period (savings transfers excluded).
  final Money totalExpenses;

  /// Money allocated to savings during the period.
  final Money allocatedSavings;

  /// Available spendable balance: income - expenses - savings.
  final Money availableBalance;

  /// Monthly budget that is still unspent (income - expenses).
  final Money remainingBudget;

  /// Savings progress toward the monthly target, 0-100 (may exceed 100).
  final int savingsProgressPercent;

  /// Overall financial health.
  final FinancialHealthStatus health;

  /// Total fixed expenses (rent, utilities, debt) in the period.
  final Money fixedExpenses;

  /// Total variable expenses in the period.
  final Money variableExpenses;

  /// Days elapsed in the period so far.
  final int daysElapsed;

  /// Days remaining in the period.
  final int daysRemaining;

  const FinancialSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.allocatedSavings,
    required this.availableBalance,
    required this.remainingBudget,
    required this.savingsProgressPercent,
    required this.health,
    required this.fixedExpenses,
    required this.variableExpenses,
    required this.daysElapsed,
    required this.daysRemaining,
  });

  /// Fraction of income consumed by expenses, 0..1+.
  double get consumptionRatio {
    if (totalIncome.minorUnits <= 0) return 0;
    return totalExpenses.minorUnits / totalIncome.minorUnits;
  }

  /// Whether spending is over income for the period.
  bool get isOverBudget => totalExpenses.minorUnits > totalIncome.minorUnits;
}
