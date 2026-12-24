
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../expenses/providers/expense_providers.dart';
import '../../savings/providers/savings_providers.dart';
import '../data/report_exporter.dart';

final reportExporterProvider = Provider<ReportExporter>((ref) => ReportExporter());

/// Financial reports with on-device PDF/CSV export.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    Future<String> Function() job,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await job();
      messenger.showSnackBar(SnackBar(content: Text('Saved report to $path')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final analysisAsync = ref.watch(financialAnalysisProvider);
    final expenses = ref.watch(expenseListProvider).value ?? const [];
    final savings = ref.watch(savingsListProvider).value ?? const [];
    final categories = ref.watch(expenseCategoryListProvider).value ?? const [];
    final categoryNames = {for (final c in categories) c.id: c.name};
    final now = DateTime.now();

    final monthExpenses = expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList();
    final byCategory = <String, int>{};
    for (final expense in monthExpenses) {
      final name = categoryNames[expense.categoryId] ?? 'Other';
      byCategory[name] = (byCategory[name] ?? 0) + expense.amount;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(Formatters.monthYear(now), style: theme.textTheme.headlineMedium),
            const SizedBox(height: 12),
            analysisAsync.when(
              loading: () => const AppCard(
                  child: SizedBox(
                      height: 80,
                      child: Center(child: CircularProgressIndicator()))),
              error: (e, _) => AppCard(child: Text('Report unavailable: $e')),
              data: (analysis) => AppCard(
                child: Column(
                  children: [
                    _ReportRow(
                        label: 'Income',
                        minor: analysis.snapshot.totalIncomeMinor,
                        currency: currency),
                    _ReportRow(
                        label: 'Expenses',
                        minor: analysis.snapshot.totalExpensesMinor,
                        currency: currency),
                    _ReportRow(
                        label: 'Savings',
                        minor: analysis.snapshot.totalSavingsMinor,
                        currency: currency),
                    const Divider(),
                    _ReportRow(
                        label: 'Balance',
                        minor: analysis.snapshot.availableBalanceMinor,
                        currency: currency,
                        bold: true),
                  ],
                ),
              ),
            ),
            SectionHeader(title: 'Spending by category'),
            AppCard(
              child: Column(
                children: [
                  for (final entry in (byCategory.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value))))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          AmountText(
                              minorUnits: entry.value,
                              currencyCode: currency,
                              fontSize: 13),
                        ],
                      ),
                    ),
                  if (byCategory.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('No expenses this month'),
                    ),
                ],
              ),
            ),
            SectionHeader(title: 'Export'),
            AppCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.picture_as_pdf),
                    title: const Text('Monthly PDF report'),
                    subtitle: const Text('Summary + category breakdown'),
                    onTap: () => _export(
                      context,
                      ref,
                      () async {
                        final analysis = analysisAsync.value;
                        if (analysis == null) throw StateError('Analysis not ready');
                        return ref.read(reportExporterProvider).exportMonthlyPdf(
                              userName: ref.read(currentUserProvider).value?.name ?? 'User',
                              currency: currency,
                              period: now,
                              snapshot: analysis.snapshot,
                              expensesByCategory: byCategory,
                              savingsTotal: analysis.snapshot.totalSavingsMinor,
                            );
                      },
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.table_chart_outlined),
                    title: const Text('Expenses CSV'),
                    onTap: () => _export(
                      context,
                      ref,
                      () => ref
                          .read(reportExporterProvider)
                          .exportExpensesCsv(expenses, categoryNames),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.savings_outlined),
                    title: const Text('Savings CSV'),
                    onTap: () => _export(
                      context,
                      ref,
                      () => ref.read(reportExporterProvider).exportSavingsCsv(savings),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final String label;
  final int minor;
  final String currency;
  final bool bold;

  const _ReportRow({
    required this.label,
    required this.minor,
    required this.currency,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleMedium
        : theme.textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(Formatters.money(minor, currency), style: style),
        ],
      ),
    );
  }
}
