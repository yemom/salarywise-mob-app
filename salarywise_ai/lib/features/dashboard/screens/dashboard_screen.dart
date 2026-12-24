
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/ai/models.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../income/providers/income_providers.dart';
import '../../transactions/providers/transaction_providers.dart';

/// Main dashboard: balance, monthly stats, forecast teaser and recent activity.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final analysisAsync = ref.watch(financialAnalysisProvider);
    final userAsync = ref.watch(currentUserProvider);
    final recent = ref.watch(transactionListProvider).take(5).toList();
    final pendingSync = ref.watch(pendingSyncCountProvider).value ?? 0;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(syncServiceProvider).syncNow(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6))),
                        const SizedBox(height: 2),
                        Text(
                          userAsync.value?.name ?? 'SalaryWise user',
                          style: theme.textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  if (pendingSync > 0)
                    Tooltip(
                      message: '$pendingSync records waiting to sync',
                      child: Badge(
                        label: Text('$pendingSync'),
                        child: IconButton(
                          icon: const Icon(Icons.cloud_upload_outlined),
                          onPressed: () => ref.read(syncServiceProvider).syncNow(),
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () => context.push(AppRoute.notifications),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              analysisAsync.when(
                loading: () => const AppCard(
                  child: SizedBox(
                      height: 120,
                      child: Center(child: CircularProgressIndicator())),
                ),
                error: (e, _) => AppCard(
                  child: Text('Could not analyze your data: $e'),
                ),
                data: (analysis) => _BalanceCard(analysis: analysis, currency: currency),
              ),
              const SizedBox(height: 16),
              analysisAsync.maybeWhen(
                data: (analysis) => Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'Income',
                        value: Formatters.money(analysis.snapshot.totalIncomeMinor, currency),
                        color: const Color(0xFF10B981),
                        icon: Icons.south_west,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        label: 'Expenses',
                        value: Formatters.money(analysis.snapshot.totalExpensesMinor, currency),
                        color: theme.colorScheme.error,
                        icon: Icons.north_east,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        label: 'Saved',
                        value: Formatters.money(analysis.snapshot.totalSavingsMinor, currency),
                        color: theme.colorScheme.secondary,
                        icon: Icons.savings_outlined,
                      ),
                    ),
                  ],
                ),
                orElse: () => const SizedBox.shrink(),
              ),
              const SizedBox(height: 8),
              analysisAsync.maybeWhen(
                data: (analysis) => _ForecastTeaser(analysis: analysis, currency: currency),
                orElse: () => const SizedBox.shrink(),
              ),
              SectionHeader(
                title: 'Recent transactions',
                trailing: TextButton(
                  onPressed: () => context.go(AppRoute.transactions),
                  child: const Text('See all'),
                ),
              ),
              if (recent.isEmpty)
                const AppCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('No transactions yet')),
                  ),
                )
              else
                for (final item in recent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (item.isExpense
                                      ? theme.colorScheme.error
                                      : const Color(0xFF10B981))
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item.isExpense ? Icons.arrow_upward : Icons.arrow_downward,
                              size: 20,
                              color: item.isExpense
                                  ? theme.colorScheme.error
                                  : const Color(0xFF10B981),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontSize: 14),
                                    overflow: TextOverflow.ellipsis),
                                Text('${item.category} · ${Formatters.shortDate(item.date)}',
                                    style: theme.textTheme.bodyMedium
                                        ?.copyWith(fontSize: 12),
                                    overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          AmountText(
                            minorUnits: item.isExpense ? -item.amountMinor : item.amountMinor,
                            currencyCode: currency,
                            signed: true,
                            fontSize: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  void _showQuickAdd(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.arrow_downward),
              title: const Text('Add income'),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(AppRoute.addIncome);
              },
            ),
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text('Add expense'),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(AppRoute.addExpense);
              },
            ),
            ListTile(
              leading: const Icon(Icons.savings),
              title: const Text('Add savings'),
              onTap: () {
                Navigator.pop(sheetContext);
                context.go(AppRoute.savings);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final FinancialAnalysisResult analysis;
  final String currency;

  const _BalanceCard({required this.analysis, required this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final risk = analysis.riskLevel;
    final riskColor = switch (risk) {
      RiskLevel.low => const Color(0xFF10B981),
      RiskLevel.moderate => const Color(0xFF3B82F6),
      RiskLevel.warning => const Color(0xFFF59E0B),
      RiskLevel.high => const Color(0xFFF97316),
      RiskLevel.critical => const Color(0xFFEF4444),
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              const Text('Available balance',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(risk.label,
                    style: TextStyle(
                        color: riskColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            Formatters.money(analysis.snapshot.availableBalanceMinor, currency),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (analysis.snapshot.budgetUtilizationPercent / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(riskColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${analysis.snapshot.budgetUtilizationPercent.toStringAsFixed(0)}% of this month\'s budget used',
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 6),
          Text(label,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
          const SizedBox(height: 2),
          Text(value,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ForecastTeaser extends StatelessWidget {
  final FinancialAnalysisResult analysis;
  final String currency;

  const _ForecastTeaser({required this.analysis, required this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final forecast = analysis.forecast;
    if (!forecast.hasEnoughData) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.insights, color: theme.colorScheme.secondary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                  'Keep recording transactions - a salary forecast appears after a few days of history.'),
            ),
          ],
        ),
      );
    }
    return AppCard(
      child: Row(
        children: [
          Icon(Icons.insights, color: theme.colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Projected before next salary', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 2),
                Text(
                  Formatters.money(forecast.projectedEndBalanceMinor, currency),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: forecast.projectedEndBalanceMinor < 0
                        ? theme.colorScheme.error
                        : null,
                  ),
                ),
              ],
            ),
          ),
          Text('${forecast.remainingDaysUntilSalary}d left',
              style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
