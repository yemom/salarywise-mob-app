
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';

/// Salary forecasting with confidence levels.
class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final analysisAsync = ref.watch(financialAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Salary forecast')),
      body: SafeArea(
        child: analysisAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Forecast unavailable: $e')),
          data: (analysis) {
            final forecast = analysis.forecast;
            if (!forecast.hasEnoughData) {
              return const EmptyState(
                icon: Icons.insights,
                title: 'Not enough data yet',
                subtitle:
                    'Record a few days of transactions and a reliable forecast will appear here. '
                    'We never show a misleading forecast without history.',
              );
            }
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                StitchHeroCard(
                  isCritical: forecast.projectedEndBalanceMinor < 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Projected end-of-cycle',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const Spacer(),
                          AppBadge(
                            label: '${(forecast.confidence * 100).round()}% conf',
                            color: forecast.projectedEndBalanceMinor < 0
                                ? const Color(0xFFFCA5A5)
                                : const Color(0xFF4ADE80),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Formatters.money(
                            forecast.projectedEndBalanceMinor, currency),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            forecast.projectedEndBalanceMinor < 0
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 16,
                            color: forecast.projectedEndBalanceMinor < 0
                                ? const Color(0xFFFCA5A5)
                                : const Color(0xFF4ADE80),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              forecast.projectedEndBalanceMinor < 0
                                  ? 'Projected shortfall before next salary.'
                                  : '${forecast.remainingDaysUntilSalary} days remaining • On track for positive balance.',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        label: 'Daily avg',
                        value: Formatters.money(forecast.averageDailySpendingMinor, currency),
                        icon: Icons.today,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        label: 'Weekly avg',
                        value: Formatters.money(forecast.averageWeeklySpendingMinor, currency),
                        icon: Icons.date_range,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        label: 'To next salary',
                        value: '${forecast.remainingDaysUntilSalary}d',
                        icon: Icons.event,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                StitchAiInsightCard(
                  title: 'Latest 10-Day Audit',
                  body: analysis.summary,
                ),
                const SizedBox(height: 12),
                FinanceCard(
                  child: Row(
                    children: [
                      const Icon(Icons.hourglass_bottom,
                          color: AppColors.stitchBlue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Estimated depletion',
                                style: theme.textTheme.bodyMedium),
                            Text(
                              forecast.predictedDepletionDate == null
                                  ? 'Not expected before salary'
                                  : Formatters.date(forecast.predictedDepletionDate!),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'How this is calculated'),
                FinanceCard(
                  child: Text(
                    'Average daily spending is your variable expenses divided by observed days. '
                    'Predicted remaining expenses = average daily spending × ${forecast.remainingDaysUntilSalary} days until salary. '
                    'Projected end balance = current available balance − predicted remaining expenses. '
                    'Confidence reflects how much history we have (${(forecast.confidence * 100).round()}%).',
                    style: theme.textTheme.bodyMedium,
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

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FinanceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.secondary),
          const SizedBox(height: 8),
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 2),
          Text(value,
              style: theme.textTheme.titleLarge,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
