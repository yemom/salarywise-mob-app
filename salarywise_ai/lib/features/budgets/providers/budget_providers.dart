
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../expenses/providers/expense_providers.dart';
import '../data/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(
    ref.watch(databaseProvider),
    ref.watch(syncServiceProvider),
  );
});

/// All budgets.
final budgetListProvider = budgetsStreamProvider;

/// Budget utilization per category: allocated vs spent this month.
class BudgetProgress {
  final Budget budget;
  final int spentMinor;

  const BudgetProgress({required this.budget, required this.spentMinor});

  double get utilization => budget.allocatedAmount <= 0
      ? 0
      : (spentMinor / budget.allocatedAmount) * 100;

  int get remainingMinor => budget.allocatedAmount - spentMinor;

  bool get isOverBudget => spentMinor > budget.allocatedAmount;
}

final budgetProgressProvider = Provider<List<BudgetProgress>>((ref) {
  final budgets = ref.watch(budgetListProvider).value ?? const <Budget>[];
  final expenses = ref.watch(expenseListProvider).value ?? const [];
  final categories = ref.watch(expenseCategoryListProvider).value ?? const [];
  final now = DateTime.now();

  final categoryNames = {for (final c in categories) c.id: c.name};
  return budgets.map((budget) {
    final spent = expenses
        .where((e) =>
            e.date.year == now.year &&
            e.date.month == now.month &&
            categoryNames[e.categoryId]?.toLowerCase() ==
                budget.categoryName.toLowerCase())
        .fold<int>(0, (sum, e) => sum + e.amount);
    return BudgetProgress(budget: budget, spentMinor: spent);
  }).toList();
});
