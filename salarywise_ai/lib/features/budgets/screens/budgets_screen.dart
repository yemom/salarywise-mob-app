
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../expenses/providers/expense_providers.dart';
import '../providers/budget_providers.dart';

/// Budget management with per-category utilization.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final progress = ref.watch(budgetProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBudget(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New budget'),
      ),
      body: SafeArea(
        child: progress.isEmpty
            ? const EmptyState(
                icon: Icons.pie_chart_outline,
                title: 'No budgets yet',
                subtitle:
                    'Set category budgets to get alerts before you overspend.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                itemCount: progress.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = progress[index];
                  final color = item.isOverBudget
                      ? theme.colorScheme.error
                      : item.utilization >= 85
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF10B981);
                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(item.budget.categoryName,
                                  style: theme.textTheme.titleMedium),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => ref
                                  .read(budgetRepositoryProvider)
                                  .deleteBudget(item.budget.id),
                            ),
                          ],
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (item.utilization / 100).clamp(0.0, 1.0),
                            minHeight: 8,
                            color: color,
                            backgroundColor: color.withValues(alpha: 0.15),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${Formatters.money(item.spentMinor, currency)} of ${Formatters.money(item.budget.allocatedAmount, currency)}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              item.isOverBudget
                                  ? 'Over by ${Formatters.money(-item.remainingMinor, currency)}'
                                  : '${item.utilization.toStringAsFixed(0)}%',
                              style: theme.textTheme.bodyMedium?.copyWith(color: color),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _showAddBudget(BuildContext context, WidgetRef ref) async {
    final amountController = TextEditingController();
    final categoryNames = (ref.read(expenseCategoryListProvider).value ?? const [])
        .map((c) => c.name)
        .toList();
    final fallback = kDefaultExpenseCategories;
    final options = categoryNames.isEmpty ? fallback : categoryNames;
    String category = options.first;
    final currency = ref.read(currencyCodeProvider);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            final now = DateTime.now();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New budget',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: options
                      .map((name) =>
                          DropdownMenuItem(value: name, child: Text(name)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => category = value ?? options.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  decoration:
                      InputDecoration(labelText: 'Monthly limit ($currency)'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final amount =
                          Formatters.parseAmountToMinor(amountController.text);
                      if (amount == null || amount <= 0) return;
                      await ref.read(budgetRepositoryProvider).addBudget(
                            categoryName: category,
                            allocatedMinor: amount,
                            periodStart: DateTime(now.year, now.month, 1),
                            periodEnd: DateTime(now.year, now.month + 1, 0),
                          );
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                    child: const Text('Create budget'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
