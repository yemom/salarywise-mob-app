
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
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
    final analysis = ref.watch(financialAnalysisProvider).value;
    final cycleSpending = analysis?.snapshot.totalExpensesMinor ?? 0;
    final anyOver = progress.any((p) => p.isOverBudget);
    final anyNear = progress.any((p) => p.utilization >= 85);
    final statusLabel =
        anyOver ? 'Over budget' : (anyNear ? 'Near limit' : 'On track');
    final statusColor = anyOver
        ? AppColors.lightCritical
        : (anyNear ? AppColors.lightWarning : AppColors.lightSuccess);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets & Reports'),
        actions: [
          IconButton(
            tooltip: 'New budget',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddBudget(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            FinanceCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total cycle spending',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.money(cycleSpending, currency),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppBadge(label: statusLabel, color: statusColor),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionHeader(
              title: 'Category utilization',
              trailing: TextButton(
                onPressed: () => _showAddBudget(context, ref),
                child: const Text('+ Add budget'),
              ),
            ),
            if (progress.isEmpty)
              const FinanceCard(
                child: EmptyState(
                  icon: Icons.pie_chart_outline,
                  title: 'No budgets yet',
                  subtitle:
                      'Set category budgets to get alerts before you overspend.',
                ),
              )
            else
              for (final item in progress) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FinanceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(item.budget.categoryName,
                                  style: theme.textTheme.titleMedium),
                            ),
                            Text(
                              '${Formatters.money(item.spentMinor, currency)} / ${Formatters.money(item.budget.allocatedAmount, currency)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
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
                            color: item.isOverBudget
                                ? AppColors.lightCritical
                                : item.utilization >= 85
                                    ? AppColors.lightWarning
                                    : AppColors.stitchBlue,
                            backgroundColor: (item.isOverBudget
                                    ? AppColors.lightCritical
                                    : item.utilization >= 85
                                        ? AppColors.lightWarning
                                        : AppColors.stitchBlue)
                                .withValues(alpha: 0.15),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.isOverBudget
                              ? 'Over by ${Formatters.money(-item.remainingMinor, currency)}'
                              : '${item.utilization.toStringAsFixed(0)}% used • ${Formatters.money(item.remainingMinor, currency)} remaining',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: item.isOverBudget
                                ? AppColors.lightCritical
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.push(AppRoute.reports),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('Export PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(AppRoute.reports),
                    icon: const Icon(Icons.table_chart_outlined, size: 18),
                    label: const Text('Export CSV'),
                  ),
                ),
              ],
            ),
          ],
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
