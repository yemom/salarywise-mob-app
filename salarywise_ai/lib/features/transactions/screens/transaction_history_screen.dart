
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../providers/transaction_providers.dart';

/// Searchable, filterable transaction history.
class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final transactions = ref.watch(transactionListProvider);
    final filter = ref.watch(transactionFilterProvider);

    // Group by date label
    final grouped = <String, List<TransactionItem>>{};
    for (final item in transactions) {
      grouped.putIfAbsent(Formatters.relativeDate(item.date), () => []).add(item);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction history')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search transactions',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: ref.watch(transactionSearchProvider).isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => ref
                              .read(transactionSearchProvider.notifier)
                              .state = '',
                        ),
                ),
                onChanged: (value) => ref
                    .read(transactionSearchProvider.notifier)
                    .state = value,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  for (final option in TransactionFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(switch (option) {
                          TransactionFilter.all => 'All',
                          TransactionFilter.income => 'Income',
                          TransactionFilter.expense => 'Expenses',
                        }),
                        selected: filter == option,
                        onSelected: (_) => ref
                            .read(transactionFilterProvider.notifier)
                            .state = option,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: transactions.isEmpty
                  ? const EmptyState(
                      icon: Icons.receipt_long,
                      title: 'No transactions found',
                      subtitle: 'Add income or expenses and they will appear here.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      children: [
                        for (final entry in grouped.entries) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(entry.key,
                                style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5))),
                          ),
                          for (final item in entry.value)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: AppCard(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                onTap: () async {
                                  if (item.isExpense) {
                                    final record = await ref
                                        .read(databaseProvider)
                                        .getExpense(item.id);
                                    if (record != null && context.mounted) {
                                      context.push(AppRoute.editExpense,
                                          extra: record);
                                    }
                                  } else {
                                    final record = await ref
                                        .read(databaseProvider)
                                        .getIncome(item.id);
                                    if (record != null && context.mounted) {
                                      context.push(AppRoute.editIncome,
                                          extra: record);
                                    }
                                  }
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: (item.isExpense
                                                ? theme.colorScheme.error
                                                : const Color(0xFF10B981))
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        item.isExpense
                                            ? Icons.arrow_upward
                                            : Icons.arrow_downward,
                                        size: 18,
                                        color: item.isExpense
                                            ? theme.colorScheme.error
                                            : const Color(0xFF10B981),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(item.title,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(fontSize: 14),
                                              overflow: TextOverflow.ellipsis),
                                          Text(item.category,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(fontSize: 12),
                                              overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    AmountText(
                                      minorUnits: item.isExpense
                                          ? -item.amountMinor
                                          : item.amountMinor,
                                      currencyCode: currency,
                                      signed: true,
                                      fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
