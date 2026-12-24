
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/analysis_providers.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../providers/savings_providers.dart';

/// Savings management: balances, goals preview and contributions.
class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final savings = ref.watch(savingsListProvider).value ?? const [];
    final goals = ref.watch(savingsGoalsProvider).value ?? const [];
    final total = ref.watch(totalSavedProvider);
    final analysis = ref.watch(financialAnalysisProvider).value;
    final cycleIncome = analysis?.snapshot.totalIncomeMinor ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings & Goals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Manage goals',
            onPressed: () => context.push(AppRoute.savingsGoals),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
          children: [
            StitchHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Total saved',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => _showAddSaving(context, ref, goals),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.stitchBlue,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Transfer',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    Formatters.money(total, currency),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${goals.length} active goal${goals.length == 1 ? '' : 's'}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (cycleIncome > 0) ...[
              const SizedBox(height: 14),
              FinanceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            size: 16, color: AppColors.stitchBlue),
                        const SizedBox(width: 8),
                        Text('50 / 30 / 20 AI Strategy',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StrategyColumn(
                            label: '50% Needs',
                            value: Formatters.money(
                                cycleIncome * 50 ~/ 100, currency),
                          ),
                        ),
                        Expanded(
                          child: _StrategyColumn(
                            label: '30% Wants',
                            value: Formatters.money(
                                cycleIncome * 30 ~/ 100, currency),
                          ),
                        ),
                        Expanded(
                          child: _StrategyColumn(
                            label: '20% Savings',
                            value: Formatters.money(
                                cycleIncome * 20 ~/ 100, currency),
                            highlight: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            SectionHeader(
              title: 'Active goals',
              trailing: TextButton(
                onPressed: () => context.push(AppRoute.savingsGoals),
                child: const Text('View all'),
              ),
            ),
            if (goals.isEmpty)
              const FinanceCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('No savings goals yet')),
                ),
              )
            else
              for (final goal in goals.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FinanceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(goal.title,
                                  style: theme.textTheme.titleMedium),
                            ),
                            Text(
                              '${goal.targetAmount <= 0 ? 0 : (goal.currentAmount / goal.targetAmount * 100).clamp(0, 100).toStringAsFixed(0)}%',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: theme.colorScheme.secondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: goal.targetAmount <= 0
                                ? 0
                                : (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${Formatters.money(goal.currentAmount, currency)} of ${Formatters.money(goal.targetAmount, currency)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
            const SectionHeader(title: 'Contributions'),
            if (savings.isEmpty)
              const EmptyState(
                icon: Icons.savings_outlined,
                title: 'No savings yet',
                subtitle: 'Start building your emergency fund.',
              )
            else
              for (final saving in savings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FinanceCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.savings,
                            color: theme.colorScheme.secondary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(saving.description ?? saving.savingsType,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontSize: 14)),
                              Text(Formatters.date(saving.date),
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(fontSize: 12)),
                            ],
                          ),
                        ),
                        AmountText(
                            minorUnits: saving.amount,
                            currencyCode: currency,
                            fontSize: 14),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => ref
                              .read(savingsRepositoryProvider)
                              .deleteSaving(saving.id),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddSaving(
      BuildContext context, WidgetRef ref, List<dynamic> goals) async {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    int? goalId;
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
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add savings', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                decoration: InputDecoration(labelText: 'Amount ($currency)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: goalId,
                decoration: const InputDecoration(labelText: 'Goal (optional)'),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('No goal')),
                  for (final goal in goals)
                    DropdownMenuItem<int?>(
                        value: goal.id as int, child: Text(goal.title as String)),
                ],
                onChanged: (value) => setState(() => goalId = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration:
                    const InputDecoration(labelText: 'Description (optional)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final minor = Formatters.parseAmountToMinor(
                        amountController.text);
                    if (minor == null || minor <= 0) return;
                    await ref.read(savingsRepositoryProvider).addSaving(
                          amountMinor: minor,
                          date: DateTime.now(),
                          goalId: goalId,
                          description: descriptionController.text.trim().isEmpty
                              ? null
                              : descriptionController.text.trim(),
                        );
                    await ref.read(immediateAnalysisProvider).run();
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StrategyColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StrategyColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.stitchBlueSoft
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: highlight
                  ? AppColors.stitchBlue
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: highlight ? AppColors.stitchBlue : null,
            ),
          ),
        ],
      ),
    );
  }
}
