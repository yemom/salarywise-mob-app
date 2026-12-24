
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../providers/expense_providers.dart';

/// Expense management: grouped list with monthly total.
class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final expenses = ref.watch(expenseListProvider).value ?? const [];
    final categories = ref.watch(expenseCategoryListProvider).value ?? const [];
    final monthlyTotal = ref.watch(monthlyExpenseTotalProvider);
    final categoryNames = {for (final c in categories) c.id: c.name};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoute.addExpense),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: AppCard(
                child: Row(
                  children: [
                    Icon(Icons.north_east, color: theme.colorScheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('This month', style: theme.textTheme.bodyMedium),
                          Text(
                            Formatters.money(monthlyTotal, currency),
                            style: theme.textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push(AppRoute.addExpense),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: expenses.isEmpty
                  ? EmptyState(
                      icon: Icons.north_east,
                      title: 'No expenses yet',
                      subtitle: 'Track spending by adding your first expense.',
                      action: FilledButton(
                        onPressed: () => context.push(AppRoute.addExpense),
                        child: const Text('Add expense'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: expenses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final expense = expenses[index];
                        return AppCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          onTap: () =>
                              context.push(AppRoute.editExpense, extra: expense),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(expense.title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(fontSize: 14)),
                                    Text(
                                      '${categoryNames[expense.categoryId] ?? 'Other'} · ${Formatters.date(expense.date)}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              AmountText(
                                minorUnits: expense.amount,
                                currencyCode: currency,
                                fontSize: 14,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
