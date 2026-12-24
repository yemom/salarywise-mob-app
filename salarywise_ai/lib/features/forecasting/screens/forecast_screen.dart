
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_header.dart';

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
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Projected end balance', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.money(forecast.projectedEndBalanceMinor, currency),
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: forecast.projectedEndBalanceMinor < 0
                              ? theme.colorScheme.error
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            forecast.projectedEndBalanceMinor < 0
                                ? Icons.warning_amber
                                : Icons.check_circle_outline,
                            size: 16,
                            color: forecast.projectedEndBalanceMinor < 0
                                ? theme.colorScheme.error
                                : const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              forecast.projectedEndBalanceMinor < 0
                                  ? 'You may run short before your next salary.'
                                  : 'You are expected to stay positive until your next salary.',
                              style: theme.textTheme.bodyMedium,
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
                        label: 'Avg / day',
                        value: Formatters.money(forecast.averageDailySpendingMinor, currency),
                        icon: Icons.today,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        label: 'Avg / week',
                        value: Formatters.money(forecast.averageWeeklySpendingMinor, currency),
                        icon: Icons.date_range,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        label: 'Days to salary',
                        value: '${forecast.remainingDaysUntilSalary}',
                        icon: Icons.event,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        label: 'Confidence',
                        value: '${(forecast.confidence * 100).round()}%',
                        icon: Icons.verified_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_bottom, color: theme.colorScheme.secondary),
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
                AppCard(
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
    return AppCard(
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
