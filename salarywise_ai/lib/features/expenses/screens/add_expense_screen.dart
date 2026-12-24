
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/salarywise_database.dart';
import '../../../core/providers/analysis_providers.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/formatters.dart';
import '../providers/expense_providers.dart';

/// Add or edit an expense record.
class AddExpenseScreen extends ConsumerStatefulWidget {
  final Expense? existing;

  const AddExpenseScreen({super.key, this.existing});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customCategoryController = TextEditingController();
  String? _category;
  String _paymentMethod = 'cash';
  bool _recurring = false;
  DateTime _date = DateTime.now();
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _titleController.text = existing.title;
      _amountController.text = (existing.amount / 100).toStringAsFixed(2);
      _descriptionController.text = existing.description ?? '';
      _paymentMethod = existing.paymentMethod;
      _recurring = existing.isRecurring;
      _date = existing.date;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_category == null) {
      final categories =
          ref.read(expenseCategoryListProvider).value ?? const [];
      final names = categories.map((c) => c.name).toList();
      if (_isEditing && widget.existing != null) {
        final existingId = widget.existing!.categoryId;
        _category = names.isEmpty
            ? null
            : categories
                .firstWhere((c) => c.id == existingId,
                    orElse: () => categories.first)
                .name;
      } else if (names.isNotEmpty) {
        _category = names.first;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _customCategoryController.dispose();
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
    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Choose a category')));
      return;
    }
    final amountMinor = Formatters.parseAmountToMinor(_amountController.text) ?? 0;
    if (amountMinor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter an amount greater than zero')));
      return;
    }
    setState(() => _saving = true);
    try {
      final repository = ref.read(expenseRepositoryProvider);
      if (_isEditing) {
        await repository.updateExpense(
          id: widget.existing!.id,
          title: _titleController.text.trim(),
          amountMinor: amountMinor,
          categoryName: _category!,
          date: _date,
          paymentMethod: _paymentMethod,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          recurring: _recurring,
        );
      } else {
        await repository.addExpense(
          title: _titleController.text.trim(),
          amountMinor: amountMinor,
          categoryName: _category!,
          date: _date,
          paymentMethod: _paymentMethod,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          recurring: _recurring,
        );
      }
      // Event-driven intelligence: evaluate alerts immediately after the write.
      await ref.read(immediateAnalysisProvider).run();
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyCodeProvider);
    final categories = ref.watch(expenseCategoryListProvider).value ?? const [];
    final categoryNames = categories.isEmpty
        ? kDefaultExpenseCategories
        : categories.map((c) => c.name).toList();
    if (_category != null && !categoryNames.contains(_category)) {
      // keep selected value valid
      _category = categoryNames.contains(_category) ? _category : categoryNames.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit expense' : 'Add expense'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await ref
                    .read(expenseRepositoryProvider)
                    .deleteExpense(widget.existing!.id);
                if (context.mounted) Navigator.of(context).pop(true);
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              if (!_isEditing) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Text(
                            'Expense',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => context.pushReplacement(AppRoute.addIncome),
                          borderRadius: BorderRadius.circular(9),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Text(
                              'Income',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              FinanceCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    Text(
                      'Amount ($currency)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _amountController,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0.00',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      validator: (v) =>
                          Formatters.parseAmountToMinor(v ?? '') == null
                              ? 'Enter a valid amount'
                              : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category ?? categoryNames.first,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categoryNames
                    .map((name) => DropdownMenuItem(value: name, child: Text(name)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customCategoryController,
                      decoration: const InputDecoration(
                          labelText: 'Or create a custom category'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.add),
                    onPressed: () async {
                      final name = _customCategoryController.text.trim();
                      if (name.isEmpty) return;
                      await ref
                          .read(expenseRepositoryProvider)
                          .ensureCategory(name);
                      _customCategoryController.clear();
                      setState(() => _category = name);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(labelText: 'Payment method'),
                items: PaymentMethod.values
                    .map((m) => DropdownMenuItem(
                        value: m.name, child: Text(m.label)))
                    .toList(),
                onChanged: (v) => setState(() => _paymentMethod = v ?? 'cash'),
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
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recurring expense'),
                subtitle: const Text('For bills repeating every month'),
                value: _recurring,
                onChanged: (v) => setState(() => _recurring = v),
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(_isEditing ? 'Save changes' : 'Save expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
