
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../auth/session_controller.dart';
import '../data/setup_repository.dart';

final setupRepositoryProvider = Provider<SetupRepository>((ref) {
  return SetupRepository(ref.watch(databaseProvider));
});

/// Collects the user's initial financial profile.
class FinancialSetupScreen extends ConsumerStatefulWidget {
  const FinancialSetupScreen({super.key});

  @override
  ConsumerState<FinancialSetupScreen> createState() => _FinancialSetupScreenState();
}

class _FinancialSetupScreenState extends ConsumerState<FinancialSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _salaryController = TextEditingController();
  final _paymentDayController = TextEditingController(text: '1');
  final _additionalIncomeController = TextEditingController();
  final _existingSavingsController = TextEditingController();
  final _fixedExpensesController = TextEditingController();
  final _savingsTargetController = TextEditingController();
  final _goalTitleController = TextEditingController();
  final _goalTargetController = TextEditingController();

  String _currency = 'ETB';
  String _frequency = 'monthly';
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _salaryController.dispose();
    _paymentDayController.dispose();
    _additionalIncomeController.dispose();
    _existingSavingsController.dispose();
    _fixedExpensesController.dispose();
    _savingsTargetController.dispose();
    _goalTitleController.dispose();
    _goalTargetController.dispose();
    super.dispose();
  }

  int _minor(TextEditingController controller) {
    if (controller.text.trim().isEmpty) return 0;
    return Formatters.parseAmountToMinor(controller.text) ?? 0;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(setupRepositoryProvider).completeSetup(
            fullName: _nameController.text.trim(),
            salaryMinor: _minor(_salaryController),
            currency: _currency,
            salaryPaymentDay: int.parse(_paymentDayController.text),
            salaryFrequency: _frequency,
            monthlySavingsTargetMinor: _minor(_savingsTargetController),
            additionalIncomeMinor: _minor(_additionalIncomeController),
            existingSavingsMinor: _minor(_existingSavingsController),
            fixedExpensesMinor: _minor(_fixedExpensesController),
            financialGoalTitle: _goalTitleController.text.trim().isEmpty
                ? null
                : _goalTitleController.text.trim(),
            financialGoalTargetMinor: _goalTargetController.text.trim().isEmpty
                ? null
                : Formatters.parseAmountToMinor(_goalTargetController.text),
          );
      ref.read(sessionProvider.notifier).markOnboarded();
      if (mounted) context.go(AppRoute.pin);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save your setup: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('SalaryWise AI'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Step 1 of 2',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.stitchMutedText,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Set up your salary profile',
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Tailor your cycle, currency (ETB default), and savings goals — all stored offline.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _salaryController,
                      decoration: const InputDecoration(labelText: 'Monthly salary'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      validator: (v) {
                        final amount = Formatters.parseAmountToMinor(v ?? '');
                        return (amount == null || amount <= 0)
                            ? 'Enter a valid salary'
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: _currency,
                      decoration: const InputDecoration(labelText: 'Currency'),
                      items: AppCurrencies.all
                          .map((c) => DropdownMenuItem(
                              value: c.code, child: Text(c.code)))
                          .toList(),
                      onChanged: (v) => setState(() => _currency = v ?? 'ETB'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Salary schedule',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final option in const [
                    ('monthly', 'Monthly'),
                    ('biweekly', 'Biweekly'),
                    ('weekly', 'Weekly'),
                    ('custom', 'Custom'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          label: SizedBox(
                            width: double.infinity,
                            child: Text(
                              option.$2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          selected: _frequency == option.$1,
                          onSelected: (_) =>
                              setState(() => _frequency = option.$1),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentDayController,
                decoration:
                    const InputDecoration(labelText: 'Salary payment day (1 - 31)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final day = int.tryParse(v ?? '');
                  return (day == null || day < 1 || day > 31) ? '1 - 31' : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _savingsTargetController,
                decoration: const InputDecoration(
                    labelText: 'Monthly savings target (optional)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              ),
              const SizedBox(height: 24),
              Text('Already have records? (optional)',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                controller: _additionalIncomeController,
                decoration: const InputDecoration(labelText: 'Additional income this month'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _existingSavingsController,
                decoration: const InputDecoration(labelText: 'Existing savings'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fixedExpensesController,
                decoration: const InputDecoration(labelText: 'Fixed monthly expenses'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              ),
              const SizedBox(height: 24),
              Text('Financial goal (optional)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _goalTitleController,
                      decoration:
                          const InputDecoration(labelText: 'Goal name (e.g. Laptop)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _goalTargetController,
                      decoration: const InputDecoration(labelText: 'Target amount'),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Continue to PIN Setup'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
