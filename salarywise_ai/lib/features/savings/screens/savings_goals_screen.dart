
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../providers/savings_providers.dart';

/// Savings goals management.
class SavingsGoalsScreen extends ConsumerWidget {
  const SavingsGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final goals = ref.watch(savingsGoalsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Savings goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGoal(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New goal'),
      ),
      body: SafeArea(
        child: goals.isEmpty
            ? const EmptyState(
                icon: Icons.flag_outlined,
                title: 'No goals yet',
                subtitle:
                    'Create goals like an emergency fund, a laptop or education.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                itemCount: goals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final progress = goal.targetAmount <= 0
                      ? 0.0
                      : (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0);
                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              (goal.status == 'completed')
                                  ? Icons.check_circle
                                  : Icons.flag,
                              color: (goal.status == 'completed')
                                  ? const Color(0xFF10B981)
                                  : theme.colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(goal.title,
                                  style: theme.textTheme.titleMedium),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => ref
                                  .read(savingsRepositoryProvider)
                                  .deleteGoal(goal.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                              value: progress, minHeight: 8),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${Formatters.money(goal.currentAmount, currency)} of ${Formatters.money(goal.targetAmount, currency)}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Text('${(progress * 100).round()}%',
                                style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.secondary)),
                          ],
                        ),
                        if (goal.targetDate != null)
                          Text('Target: ${Formatters.date(goal.targetDate!)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5))),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _showAddGoal(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    DateTime? targetDate;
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
              Text('New savings goal',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Goal name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetController,
                decoration: InputDecoration(labelText: 'Target amount ($currency)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(targetDate == null
                    ? 'Target date (optional)'
                    : Formatters.date(targetDate!)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.now().add(const Duration(days: 90)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => targetDate = picked);
                },
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final target =
                        Formatters.parseAmountToMinor(targetController.text);
                    if (titleController.text.trim().isEmpty ||
                        target == null ||
                        target <= 0) {
                      return;
                    }
                    await ref.read(savingsRepositoryProvider).addGoal(
                          title: titleController.text.trim(),
                          targetAmountMinor: target,
                          targetDate: targetDate,
                        );
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  child: const Text('Create goal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
