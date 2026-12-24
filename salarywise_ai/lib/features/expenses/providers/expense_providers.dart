
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../data/expense_repository.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(
    ref.watch(databaseProvider),
    ref.watch(syncServiceProvider),
  );
});

/// All expense records.
final expenseListProvider = expensesStreamProvider;

/// Expense categories.
final expenseCategoryListProvider = expenseCategoriesStreamProvider;

/// Default category names offered when adding expenses.
const kDefaultExpenseCategories = [
  'Food and groceries',
  'Transportation',
  'Rent',
  'Electricity',
  'Water',
  'Internet',
  'Mobile data',
  'Education',
  'Healthcare',
  'Entertainment',
  'Clothing',
  'Family support',
  'Debt',
  'Shopping',
  'Emergency expenses',
  'Other',
];

/// Current month expenses in minor units.
final monthlyExpenseTotalProvider = Provider<int>((ref) {
  final rows = ref.watch(expenseListProvider).value ?? const [];
  final now = DateTime.now();
  return rows
      .where((r) => r.date.year == now.year && r.date.month == now.month)
      .fold<int>(0, (sum, r) => sum + r.amount);
});

/// Today's expenses in minor units.
final todayExpenseTotalProvider = Provider<int>((ref) {
  final rows = ref.watch(expenseListProvider).value ?? const [];
  final now = DateTime.now();
  return rows
      .where((r) =>
          r.date.year == now.year && r.date.month == now.month && r.date.day == now.day)
      .fold<int>(0, (sum, r) => sum + r.amount);
});
