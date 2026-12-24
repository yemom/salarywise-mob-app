
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../providers/income_providers.dart';

/// Income management: list, totals and add button.
class IncomeListScreen extends ConsumerWidget {
  const IncomeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final incomes = ref.watch(incomeListProvider).value ?? const [];
    final monthlyTotal = ref.watch(monthlyIncomeTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Income'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoute.addIncome),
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
                    Icon(Icons.south_west, color: const Color(0xFF10B981)),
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
                      onPressed: () => context.push(AppRoute.addIncome),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: incomes.isEmpty
                  ? EmptyState(
                      icon: Icons.south_west,
                      title: 'No income yet',
                      subtitle: 'Record your salary and other income to get started.',
                      action: FilledButton(
                        onPressed: () => context.push(AppRoute.addIncome),
                        child: const Text('Add income'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: incomes.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final income = incomes[index];
                        return AppCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          onTap: () => context.push(AppRoute.editIncome, extra: income),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(income.title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(fontSize: 14)),
                                    Text(
                                      '${income.incomeType} · ${Formatters.date(income.date)}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              AmountText(
                                minorUnits: income.amount,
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
