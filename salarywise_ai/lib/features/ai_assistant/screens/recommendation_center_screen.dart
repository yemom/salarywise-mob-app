
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';

/// AI recommendation center: grounded recommendations + anomalies.
class RecommendationCenterScreen extends ConsumerWidget {
  const RecommendationCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final analysisAsync = ref.watch(financialAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AI recommendations')),
      body: SafeArea(
        child: analysisAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not analyze: $e')),
          data: (analysis) {
            if (analysis.recommendations.isEmpty && analysis.anomalies.isEmpty) {
              return const EmptyState(
                icon: Icons.auto_awesome,
                title: 'No recommendations yet',
                subtitle:
                    'Add income and expenses and personalized advice will appear here.',
              );
            }
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                StitchHeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Savings & Expense Intelligence',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${analysis.recommendations.length} personalized insights',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Risk Score: ${analysis.riskScore}/100 (${analysis.riskLevel.label})',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (analysis.anomalies.isNotEmpty) ...[
                  const SectionHeader(title: 'Unusual spending'),
                  for (final anomaly in analysis.anomalies)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FinanceCard(
                        borderColor: AppColors.lightCritical.withValues(alpha: 0.4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.stitchCriticalSoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.warning_amber_rounded,
                                  color: AppColors.lightCritical, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(anomaly.category,
                                      style: theme.textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(anomaly.message,
                                      style: theme.textTheme.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                const SectionHeader(title: 'Recommendations'),
                for (final recommendation in analysis.recommendations)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FinanceCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PriorityIcon(priority: recommendation.priority),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(recommendation.title,
                                          style: theme.textTheme.titleMedium),
                                    ),
                                    if (recommendation.amountMinor != 0)
                                      AppBadge(
                                        label: Formatters.money(
                                            recommendation.amountMinor.abs(),
                                            currency),
                                        color: AppColors.stitchBlue,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(recommendation.message,
                                    style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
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

class _PriorityIcon extends StatelessWidget {
  final String priority;

  const _PriorityIcon({required this.priority});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (priority) {
      'CRITICAL' => (Icons.error, const Color(0xFFEF4444)),
      'WARNING' => (Icons.warning_amber, const Color(0xFFF59E0B)),
      'SUCCESS' => (Icons.check_circle, const Color(0xFF10B981)),
      _ => (Icons.lightbulb_outline, const Color(0xFF3B82F6)),
    };
    return Icon(icon, color: color);
  }
}
