
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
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
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
              child: StitchHeroCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cycle expenses',
                              style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.money(monthlyTotal, currency),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => context.push(AppRoute.addExpense),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.stitchBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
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
                        return FinanceCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          onTap: () =>
                              context.push(AppRoute.editExpense, extra: expense),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: AppColors.stitchCriticalSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.north_east_rounded,
                                    color: AppColors.lightCritical, size: 18),
                              ),
                              const SizedBox(width: 12),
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
