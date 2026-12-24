
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/salarywise_database.dart';
import '../../../core/providers/analysis_providers.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../providers/income_providers.dart';

/// Add or edit an income record.
class AddIncomeScreen extends ConsumerStatefulWidget {
  final IncomeData? existing;

  const AddIncomeScreen({super.key, this.existing});

  @override
  ConsumerState<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends ConsumerState<AddIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late String _incomeType;
  late String _status;
  late DateTime _date;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing == null ? '' : (existing.amount / 100).toStringAsFixed(2),
    );
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _incomeType = existing?.incomeType ?? 'salary';
    _status = existing?.status ?? 'received';
    _date = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amountMinor = Formatters.parseAmountToMinor(_amountController.text) ?? 0;
    if (amountMinor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter an amount greater than zero')));
      return;
    }

    final repository = ref.read(incomeRepositoryProvider);

    // Prevent duplicate salary entries for the same payment period.
    if (!_isEditing && _incomeType == 'salary') {
      final duplicate = await repository.hasSalaryForPeriod(_date);
      if (duplicate) {
        if (!mounted) return;
        final proceed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Salary already recorded'),
            content: const Text(
                'A salary entry already exists for this month. Add another anyway?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Add anyway')),
            ],
          ),
        );
        if (proceed != true) return;
      }
    }

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await repository.updateIncome(
          id: widget.existing!.id,
          title: _titleController.text.trim(),
          amountMinor: amountMinor,
          category: _incomeType,
          date: _date,
          incomeType: _incomeType,
          status: _status,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );
      } else {
        await repository.addIncome(
          title: _titleController.text.trim(),
          amountMinor: amountMinor,
          category: _incomeType,
          date: _date,
          incomeType: _incomeType,
          status: _status,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );
      }
      await ref.read(immediateAnalysisProvider).run();
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyCodeProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit income' : 'Add income'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await ref
                    .read(incomeRepositoryProvider)
                    .deleteIncome(widget.existing!.id);
                if (context.mounted) Navigator.of(context).pop(true);
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: 'Amount ($currency)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validator: (v) =>
                    Formatters.parseAmountToMinor(v ?? '') == null
                        ? 'Enter a valid amount'
                        : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _incomeType,
                decoration: const InputDecoration(labelText: 'Income type'),
                items: IncomeType.values
                    .map((t) => DropdownMenuItem(
                        value: t.name, child: Text(t.label)))
                    .toList(),
                onChanged: (v) => setState(() => _incomeType = v ?? 'salary'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: IncomeStatus.values
                    .map((s) => DropdownMenuItem(
                        value: s.name, child: Text(s.label)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? 'received'),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(Formatters.date(_date)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isEditing ? 'Save changes' : 'Add income'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
