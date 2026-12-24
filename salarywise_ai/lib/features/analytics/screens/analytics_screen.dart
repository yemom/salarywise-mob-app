
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../expenses/providers/expense_providers.dart';

const _chartColors = [
  AppColors.stitchBlue,
  AppColors.stitchNavy,
  AppColors.lightSuccess,
  AppColors.lightWarning,
  AppColors.stitchBronze,
  AppColors.lightCritical,
  Color(0xFF06B6D4),
  Color(0xFF8B5CF6),
];

/// Spending analytics with pie and trend charts.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final expenses = ref.watch(expenseListProvider).value ?? const [];
    final incomes = ref.watch(incomeStreamProvider).value ?? const [];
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
    final sortedCategories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sortedCategories.fold<int>(0, (sum, e) => sum + e.value);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(Formatters.monthYear(now), style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            if (sortedCategories.isEmpty)
              const AppCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                      child: Text('Add expenses to see your spending breakdown')),
                ),
              )
            else
              AppCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 60,
                          sections: [
                            for (var i = 0; i < sortedCategories.length; i++)
                              PieChartSectionData(
                                value: sortedCategories[i].value.toDouble(),
                                color: _chartColors[i % _chartColors.length],
                                title: total > 0
                                    ? '${(sortedCategories[i].value / total * 100).round()}%'
                                    : '',
                                radius: 44,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < sortedCategories.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: _chartColors[i % _chartColors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(sortedCategories[i].key)),
                            Text(
                              Formatters.money(sortedCategories[i].value, currency),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            SectionHeader(title: 'Income vs expenses (6 months)'),
            AppCard(
              child: SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final date = DateTime(now.year, now.month - 5 + value.toInt());
                            return Text(
                              _monthLabel(date.month),
                              style: const TextStyle(fontSize: 10),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < 6; i++)
                        BarChartGroupData(
                          x: i,
                          barsSpace: 2,
                          barRods: [
                            BarChartRodData(
                              toY: _monthTotal(incomes, now, i).toDouble(),
                              color: const Color(0xFF10B981),
                              width: 8,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            BarChartRodData(
                              toY: _monthTotal(expenses, now, i).toDouble(),
                              color: theme.colorScheme.error,
                              width: 8,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _LegendDot(color: const Color(0xFF10B981), label: 'Income'),
                const SizedBox(width: 16),
                _LegendDot(color: theme.colorScheme.error, label: 'Expenses'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _monthLabel(int month) {
    const labels = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return labels[(month - 1) % 12];
  }

  static int _monthTotal(List<dynamic> rows, DateTime now, int monthsAgo) {
    final target = DateTime(now.year, now.month - (5 - monthsAgo), 1);
    return rows
        .where((r) =>
            r.date.year == target.year && r.date.month == target.month)
        .fold<int>(0, (sum, r) => sum + (r.amount as int));
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
