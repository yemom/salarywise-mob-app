import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/ai/models.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';

/// Dedicated Financial Health screen showing the 0-100 risk score,
/// essential vs discretionary breakdown, savings rate, depletion forecast,
/// and evidence-backed risk mitigation steps.
class FinancialHealthScreen extends ConsumerWidget {
  const FinancialHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final analysisAsync = ref.watch(financialAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Financial Health')),
      body: SafeArea(
        child: analysisAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Financial health unavailable: $e')),
          data: (analysis) {
            final snapshot = analysis.snapshot;
            final forecast = analysis.forecast;
            final isHighRisk = analysis.riskScore >= 50 ||
                analysis.riskLevel == RiskLevel.critical ||
                analysis.riskLevel == RiskLevel.high;

            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                StitchHeroCard(
                  isCritical: analysis.riskLevel == RiskLevel.critical,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Financial Risk Score',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${analysis.riskScore} / 100',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AppBadge(
                              label: analysis.riskLevel.label,
                              color: isHighRisk
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFF4ADE80),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 64,
                        height: 64,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: (100 - analysis.riskScore) / 100,
                              strokeWidth: 6,
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isHighRisk
                                    ? const Color(0xFFFCA5A5)
                                    : const Color(0xFF4ADE80),
                              ),
                            ),
                            Text(
                              '${100 - analysis.riskScore}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FinanceCard(
                        padding: const EdgeInsets.all(14),
                        child: MetricTile(
                          label: 'Savings rate',
                          value: '${analysis.savingsRatePercent.toStringAsFixed(1)}%',
                          icon: Icons.savings_outlined,
                          iconColor: AppColors.stitchBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FinanceCard(
                        padding: const EdgeInsets.all(14),
                        child: MetricTile(
                          label: 'Payday projection',
                          value: forecast.hasEnoughData
                              ? Formatters.money(
                                  forecast.projectedEndBalanceMinor, currency)
                              : 'Gathering data',
                          icon: Icons.insights,
                          iconColor: forecast.projectedEndBalanceMinor < 0
                              ? AppColors.lightCritical
                              : AppColors.lightSuccess,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FinanceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Income vs Expenses & Necessity Split',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      LabelValueRow(
                        label: 'Confirmed cycle income',
                        value: Formatters.money(snapshot.totalIncomeMinor, currency),
                        valueColor: AppColors.lightSuccess,
                      ),
                      LabelValueRow(
                        label: 'Total expenses',
                        value: Formatters.money(snapshot.totalExpensesMinor, currency),
                        valueColor: AppColors.lightCritical,
                      ),
                      LabelValueRow(
                        label: 'Essential expenses',
                        value: Formatters.money(
                            analysis.essentialExpensesMinor, currency),
                      ),
                      LabelValueRow(
                        label: 'Discretionary expenses',
                        value: Formatters.money(
                            analysis.discretionaryExpensesMinor, currency),
                      ),
                      LabelValueRow(
                        label: 'Emergency / cycle savings',
                        value: Formatters.money(snapshot.totalSavingsMinor, currency),
                        emphasize: true,
                        valueColor: AppColors.stitchBlue,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const SectionHeader(title: 'Detected Risks & Mitigations'),
                if (analysis.risks.isEmpty)
                  const FinanceCard(
                    child: EmptyState(
                      icon: Icons.verified_user_outlined,
                      title: 'Financial position is stable',
                      subtitle: 'No major cash-flow or overspending risks detected.',
                    ),
                  )
                else
                  for (final risk in analysis.risks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FinanceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    risk.riskName,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                AppBadge(
                                  label: '${risk.level.label} (+${risk.scoreContribution})',
                                  color: risk.level == RiskLevel.critical
                                      ? AppColors.lightCritical
                                      : AppColors.lightWarning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(risk.evidence, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 6),
                            Text(
                              'Action: ${risk.recommendedAction} (${risk.estimatedImpact})',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.stitchBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                if (analysis.categoryInsights.isNotEmpty) ...[
                  const SectionHeader(title: 'Category Analysis'),
                  FinanceCard(
                    child: Column(
                      children: [
                        for (final cat in analysis.categoryInsights.take(6))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cat.category,
                                          style: theme.textTheme.titleSmall),
                                      Text(
                                        '${cat.classification.label} • ${cat.percentOfExpenses.toStringAsFixed(0)}% of spending',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.money(cat.totalMinor, currency),
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
