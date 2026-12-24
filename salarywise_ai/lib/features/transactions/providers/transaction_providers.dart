
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/financial_providers.dart';

/// Unified transaction entry (income or expense) for history views.
class TransactionItem {
  final int id;
  final String title;
  final String category;
  final int amountMinor;
  final DateTime date;
  final bool isExpense;

  const TransactionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amountMinor,
    required this.date,
    required this.isExpense,
  });
}

/// Transaction type filter.
enum TransactionFilter { all, income, expense }

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return TransactionFilter.all;
});

final transactionSearchProvider = StateProvider<String>((ref) => '');

/// All transactions merged and sorted newest first, then filtered.
final transactionListProvider = Provider<List<TransactionItem>>((ref) {
  final incomes = ref.watch(incomeStreamProvider).value ?? const [];
  final expenses = ref.watch(expensesStreamProvider).value ?? const [];
  final categories = ref.watch(expenseCategoriesStreamProvider).value ?? const [];
  final filter = ref.watch(transactionFilterProvider);
  final search = ref.watch(transactionSearchProvider).trim().toLowerCase();

  final categoryNames = {for (final c in categories) c.id: c.name};

  final items = <TransactionItem>[
    for (final i in incomes)
      TransactionItem(
        id: i.id,
        title: i.title,
        category: i.category,
        amountMinor: i.amount,
        date: i.date,
        isExpense: false,
      ),
    for (final e in expenses)
      TransactionItem(
        id: e.id,
        title: e.title,
        category: categoryNames[e.categoryId] ?? 'Other',
        amountMinor: e.amount,
        date: e.date,
        isExpense: true,
      ),
  ]..sort((a, b) => b.date.compareTo(a.date));

  return items.where((item) {
    if (filter == TransactionFilter.income && item.isExpense) return false;
    if (filter == TransactionFilter.expense && !item.isExpense) return false;
    if (search.isNotEmpty &&
        !item.title.toLowerCase().contains(search) &&
        !item.category.toLowerCase().contains(search)) {
      return false;
    }
    return true;
  }).toList();
});
