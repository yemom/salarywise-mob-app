import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/ai/models.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/services/sms_native_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../income/providers/income_providers.dart';
import '../../savings/domain/savings_recommendation_engine.dart';
import '../../savings/providers/savings_providers.dart';
import '../../sms_integration/sms_integration_service.dart';
import '../../transactions/providers/transaction_providers.dart';

/// Main dashboard matching the Stitch design system:
/// Header with offline/sync status & notifications, Dark Navy Hero Balance Card,
/// 3 Circular Quick Actions, 2x2 Metric Grid, AI Summary Card, 7-day Spending Chart,
/// and Recent Activity.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyCodeProvider);
    final analysisAsync = ref.watch(financialAnalysisProvider);
    final transactions = ref.watch(transactionListProvider);
    final recent = transactions.take(5).toList();
    final pendingSync = ref.watch(pendingSyncCountProvider).value ?? 0;
    final unreadCount = (ref.watch(notificationsStreamProvider).value ?? const [])
        .where((n) => !n.isRead)
        .length;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(syncServiceProvider).syncNow(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              // Top Stitch App Header
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.stitchNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          'SalaryWise AI',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: pendingSync > 0
                                ? AppColors.stitchWarningSoft
                                : AppColors.stitchSuccessSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: pendingSync > 0
                                      ? AppColors.lightWarning
                                      : AppColors.lightSuccess,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                pendingSync > 0
                                    ? '$pendingSync pending'
                                    : 'Offline-ready',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: pendingSync > 0
                                      ? AppColors.lightWarning
                                      : AppColors.lightSuccess,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => context.push(AppRoute.notifications),
                    icon: Badge(
                      isLabelVisible: unreadCount > 0,
                      label: Text('$unreadCount'),
                      child: const Icon(Icons.notifications_none_rounded),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Dark Navy Hero Card
              analysisAsync.when(
                loading: () => const StitchHeroCard(
                  child: SizedBox(
                    height: 140,
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                ),
                error: (e, _) => FinanceCard(
                  child: Text('Could not analyze your data: $e'),
                ),
                data: (analysis) =>
                    _StitchHeroBalanceCard(analysis: analysis, currency: currency),
              ),
              const SizedBox(height: 16),

              // 3 Circular Quick Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: StitchQuickAction(
                      icon: Icons.north_east_rounded,
                      label: 'Log expense',
                      tintColor: AppColors.lightCritical,
                      onTap: () => context.push(AppRoute.addExpense),
                    ),
                  ),
                  Expanded(
                    child: StitchQuickAction(
                      icon: Icons.south_west_rounded,
                      label: 'Add income',
                      tintColor: AppColors.lightSuccess,
                      onTap: () => context.push(AppRoute.addIncome),
                    ),
                  ),
                  Expanded(
                    child: StitchQuickAction(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Ask AI',
                      tintColor: AppColors.stitchBlue,
                      onTap: () => context.go(AppRoute.aiAssistant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 2x2 Metric Grid
              analysisAsync.maybeWhen(
                data: (analysis) => _MetricGrid(
                  snapshot: analysis.snapshot,
                  savingRatePercent: analysis.savingsRatePercent,
                  currency: currency,
                ),
                orElse: () => const SizedBox.shrink(),
              ),
              const SizedBox(height: 14),

              // SMS Synchronization & Permission Status Card
              const _SmsSyncCard(),
              const SizedBox(height: 14),

              // AI Financial Summary Card
              analysisAsync.maybeWhen(
                data: (analysis) => StitchAiInsightCard(
                  title: 'AI Financial Summary • Risk ${analysis.riskScore}/100',
                  body: analysis.summary,
                  actionLabel: 'Health & Risk',
                  onAction: () => context.push(AppRoute.financialHealth),
                ),
                orElse: () => const SizedBox.shrink(),
              ),
              const SizedBox(height: 14),

              // Spending & Forecast Chart Card (Trends | Categories | Forecast)
              analysisAsync.maybeWhen(
                data: (analysis) => _SpendingAndForecastCard(
                  transactions: transactions,
                  analysis: analysis,
                  currency: currency,
                  onViewAnalytics: () => context.push(AppRoute.analytics),
                  onViewForecast: () => context.push(AppRoute.forecast),
                ),
                orElse: () => _SpendingAndForecastCard(
                  transactions: transactions,
                  analysis: null,
                  currency: currency,
                  onViewAnalytics: () => context.push(AppRoute.analytics),
                  onViewForecast: () => context.push(AppRoute.forecast),
                ),
              ),
              const SizedBox(height: 14),

              // Personalized Saving Recommendations
              const _SavingRecommendationsSection(),

              // Recent Activity
              SectionHeader(
                title: 'Recent activity',
                trailing: TextButton(
                  onPressed: () => context.go(AppRoute.transactions),
                  child: const Text('View all'),
                ),
              ),
              if (recent.isEmpty)
                const FinanceCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('No transactions recorded yet')),
                  ),
                )
              else
                for (final item in recent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FinanceCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      onTap: () => context.go(AppRoute.transactions),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (item.isExpense
                                      ? AppColors.lightCritical
                                      : AppColors.lightSuccess)
                                  .withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item.isExpense
                                  ? Icons.shopping_bag_outlined
                                  : Icons.account_balance_outlined,
                              size: 18,
                              color: item.isExpense
                                  ? AppColors.lightCritical
                                  : AppColors.lightSuccess,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.category} • ${Formatters.shortDate(item.date)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          AmountText(
                            minorUnits: item.isExpense
                                ? -item.amountMinor
                                : item.amountMinor,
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
    );
  }
}

class _StitchHeroBalanceCard extends StatelessWidget {
  final FinancialAnalysisResult analysis;
  final String currency;

  const _StitchHeroBalanceCard({
    required this.analysis,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final snapshot = analysis.snapshot;
    final forecast = analysis.forecast;
    final isCritical = snapshot.isCritical10Percent;
    final income = snapshot.totalIncomeMinor;
    final spentRatio = income > 0
        ? (snapshot.totalExpensesMinor / income).clamp(0.0, 1.0)
        : (snapshot.budgetUtilizationPercent / 100).clamp(0.0, 1.0);
    final remainingPct = income > 0
        ? snapshot.remainingIncomePercent.clamp(0.0, 100.0)
        : (100 - snapshot.budgetUtilizationPercent).clamp(0.0, 100.0);

    return StitchHeroCard(
      isCritical: isCritical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available balance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Formatters.money(snapshot.availableBalanceMinor, currency),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${forecast.remainingDaysUntilSalary} days until next salary (${Formatters.shortDate(DateTime.now().add(Duration(days: forecast.remainingDaysUntilSalary)))})',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Circular remaining % indicator
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: remainingPct / 100,
                      strokeWidth: 5,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCritical
                            ? const Color(0xFFFCA5A5)
                            : const Color(0xFF4ADE80),
                      ),
                    ),
                    Text(
                      '${remainingPct.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isCritical) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Color(0xFFFCA5A5), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Critical: Remaining balance is ${snapshot.remainingIncomePercent.toStringAsFixed(1)}% of income (<= 10%).',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Monthly money used',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                '${Formatters.money(snapshot.totalExpensesMinor, currency)} of ${Formatters.money(income, currency)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: spentRatio,
              minHeight: 7,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                isCritical ? const Color(0xFFF87171) : AppColors.stitchBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  final FinancialSnapshot snapshot;
  final double savingRatePercent;
  final String currency;

  const _MetricGrid({
    required this.snapshot,
    required this.savingRatePercent,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final remainingBudget = math.max(0, snapshot.availableBalanceMinor);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FinanceCard(
                padding: const EdgeInsets.all(14),
                child: MetricTile(
                  label: 'Cycle income',
                  value: Formatters.money(snapshot.totalIncomeMinor, currency),
                  icon: Icons.south_west_rounded,
                  iconColor: AppColors.lightSuccess,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FinanceCard(
                padding: const EdgeInsets.all(14),
                child: MetricTile(
                  label: 'Total expenses',
                  value: Formatters.money(snapshot.totalExpensesMinor, currency),
                  icon: Icons.north_east_rounded,
                  iconColor: AppColors.lightCritical,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FinanceCard(
                padding: const EdgeInsets.all(14),
                child: MetricTile(
                  label: 'Savings (${savingRatePercent.toStringAsFixed(0)}%)',
                  value: Formatters.money(snapshot.totalSavingsMinor, currency),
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
                  label: 'Remaining budget',
                  value: Formatters.money(remainingBudget, currency),
                  icon: Icons.pie_chart_outline_rounded,
                  iconColor: AppColors.lightWarning,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpendingAndForecastCard extends StatefulWidget {
  final List<TransactionItem> transactions;
  final FinancialAnalysisResult? analysis;
  final String currency;
  final VoidCallback onViewAnalytics;
  final VoidCallback onViewForecast;

  const _SpendingAndForecastCard({
    required this.transactions,
    required this.analysis,
    required this.currency,
    required this.onViewAnalytics,
    required this.onViewForecast,
  });

  @override
  State<_SpendingAndForecastCard> createState() =>
      _SpendingAndForecastCardState();
}

class _SpendingAndForecastCardState extends State<_SpendingAndForecastCard> {
  int _tab = 0; // 0 = Trends, 1 = Categories, 2 = Forecast

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final d = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i));
      final total = widget.transactions
          .where((t) =>
              t.isExpense &&
              t.date.year == d.year &&
              t.date.month == d.month &&
              t.date.day == d.day)
          .fold<int>(0, (sum, t) => sum + t.amountMinor);
      return (date: d, totalMinor: total);
    });
    final maxMinor = days.fold<int>(1, (m, d) => math.max(m, d.totalMinor));
    final weekTotal = days.fold<int>(0, (s, d) => s + d.totalMinor);
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final byCategory = <String, int>{};
    for (final t in widget.transactions.where((t) => t.isExpense)) {
      byCategory[t.category] = (byCategory[t.category] ?? 0) + t.amountMinor;
    }
    final topCategories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return FinanceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Spending & Forecast',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed:
                    _tab == 2 ? widget.onViewForecast : widget.onViewAnalytics,
                child: Text(_tab == 2 ? 'Forecast' : 'Analytics'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                for (final entry in const [
                  (0, 'Trends'),
                  (1, 'Categories'),
                  (2, 'Forecast'),
                ])
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _tab = entry.$1),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: _tab == entry.$1
                              ? theme.colorScheme.surface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          entry.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: _tab == entry.$1
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _tab == entry.$1
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_tab == 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Last 7 days spending',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  Formatters.money(weekTotal, widget.currency),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 88,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < days.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Flexible(
                              child: FractionallySizedBox(
                                heightFactor: days[i].totalMinor == 0
                                    ? 0.08
                                    : (days[i].totalMinor / maxMinor)
                                        .clamp(0.12, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: i == 6
                                        ? AppColors.stitchBlue
                                        : (days[i].totalMinor > 0
                                            ? AppColors.stitchNavy
                                                .withValues(alpha: 0.75)
                                            : theme.colorScheme.outline),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              weekdayLabels[days[i].date.weekday - 1],
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ] else if (_tab == 1) ...[
            if (topCategories.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('No expense categories yet')),
              )
            else
              for (final cat in topCategories.take(4))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(cat.key,
                            style: theme.textTheme.bodyMedium,
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text(
                        Formatters.money(cat.value, widget.currency),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
          ] else ...[
            if (widget.analysis == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('Forecast loading...')),
              )
            else
              Column(
                children: [
                  LabelValueRow(
                    label: 'Daily avg spending',
                    value: Formatters.money(
                        widget.analysis!.forecast.averageDailySpendingMinor,
                        widget.currency),
                  ),
                  LabelValueRow(
                    label: 'Projected end balance',
                    value: Formatters.money(
                        widget.analysis!.forecast.projectedEndBalanceMinor,
                        widget.currency),
                    emphasize: true,
                    valueColor:
                        widget.analysis!.forecast.projectedEndBalanceMinor < 0
                            ? AppColors.lightCritical
                            : AppColors.lightSuccess,
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _SmsSyncCard extends ConsumerWidget {
  const _SmsSyncCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final smsState = ref.watch(smsIntegrationNotifierProvider);
    final progress = smsState.syncProgress;

    if (progress.isRunning) {
      return FinanceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    progress.message ?? 'Synchronizing SMS transactions...',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress.fraction),
            ),
          ],
        ),
      );
    }

    // Prompt for SMS permission if not yet granted and not dismissed.
    if (!smsState.readSmsGranted &&
        !smsState.smsPermissionGranted &&
        !smsState.permissionPromptDismissed) {
      final permanentlyDenied = smsState.readStatus == 'permanentlyDenied' ||
          smsState.receiveStatus == 'permanentlyDenied';
      return FinanceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sms_outlined,
                    size: 18, color: AppColors.stitchBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Automatic SMS Transaction Sync',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss',
                  icon: const Icon(Icons.close, size: 18),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => ref
                      .read(smsIntegrationNotifierProvider.notifier)
                      .dismissPermissionPrompt(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'SalaryWise AI can analyze your banking and mobile-money transaction messages to automatically record your income, expenses, and transfers. Your financial SMS data is processed and stored locally on your device. It is not uploaded to a server for SMS processing.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    if (permanentlyDenied) {
                      await SmsNativeService.instance.openAppSettings();
                      return;
                    }
                    final rec =
                        await SmsNativeService.instance.requestPermission();
                    final read = await SmsNativeService.instance
                        .requestReadInboxPermission();
                    final recOk = rec['granted'] == true;
                    final readOk =
                        read['canReadInbox'] == true || read['granted'] == true;
                    if (recOk || readOk) {
                      await SmsNativeService.instance.setSmsEnabled(true);
                      await ref
                          .read(smsIntegrationServiceProvider)
                          .runStartupSyncIfPermitted();
                    }
                    await ref
                        .read(smsIntegrationNotifierProvider.notifier)
                        .refreshStatus();
                  },
                  child: Text(
                    permanentlyDenied ? 'Open Android Settings' : 'Enable SMS Sync',
                  ),
                ),
                TextButton(
                  onPressed: () => context.push(AppRoute.smsManualImport),
                  child: const Text('Manual paste'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Active/configured SMS status summary.
    return FinanceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                smsState.readSmsGranted || smsState.smsPermissionGranted
                    ? Icons.sync_rounded
                    : Icons.sms_failed_outlined,
                size: 18,
                color: smsState.readSmsGranted || smsState.smsPermissionGranted
                    ? AppColors.lightSuccess
                    : AppColors.lightWarning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  smsState.readSmsGranted
                      ? 'SMS Sync Active'
                      : 'SMS Permission Limited',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (smsState.readSmsGranted)
                TextButton(
                  onPressed: () =>
                      ref.read(smsIntegrationServiceProvider).syncInbox(),
                  child: const Text('Sync now'),
                )
              else
                TextButton(
                  onPressed: () => context.push(AppRoute.smsIntegration),
                  child: const Text('Manage'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            smsState.lastSyncAt != null
                ? 'Last sync: ${Formatters.shortDate(smsState.lastSyncAt!)} • Imported ${smsState.lastImportedCount}, skipped ${smsState.lastSkippedCount}, review ${smsState.pendingCount}'
                : 'Pending review: ${smsState.pendingCount} • Needs attention: ${smsState.deadLetterCount}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (smsState.pendingCount > 0 || smsState.deadLetterCount > 0) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: () => context.push(AppRoute.smsReview),
                icon: const Icon(Icons.rate_review_outlined, size: 16),
                label: Text(
                  'Review ${smsState.pendingCount} pending SMS transaction${smsState.pendingCount == 1 ? '' : 's'}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SavingRecommendationsSection extends ConsumerWidget {
  const _SavingRecommendationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final recommendations = ref.watch(savingsRecommendationsProvider);
    if (recommendations.isEmpty) return const SizedBox.shrink();

    final top = recommendations.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Saving recommendations',
          trailing: TextButton(
            onPressed: () => context.push(AppRoute.recommendations),
            child: const Text('View all'),
          ),
        ),
        for (final rec in top)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FinanceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded,
                          size: 18, color: AppColors.stitchBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rec.title,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.stitchBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          rec.confidenceLevel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.stitchBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rec.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  if (rec.evidence.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Evidence: ${rec.evidence} (${rec.analysisPeriod})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (rec.amount.minorUnits > 0)
                        Expanded(
                          child: Text(
                            'Est. ${rec.amount.toDisplayString()} ${rec.periodLabel}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.lightSuccess,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (rec.dismissible)
                        TextButton(
                          onPressed: () {
                            final current =
                                ref.read(dismissedRecommendationIdsProvider);
                            ref
                                .read(dismissedRecommendationIdsProvider.notifier)
                                .state = {...current, rec.id};
                          },
                          child: const Text('Dismiss'),
                        ),
                      const SizedBox(width: 4),
                      FilledButton.tonal(
                        onPressed: () => _handleAction(context, rec),
                        child: Text(rec.actionLabel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  void _handleAction(BuildContext context, SavingsRecommendation rec) {
    switch (rec.strategy) {
      case 'food_increase':
      case 'near_budget':
        context.push(AppRoute.budgets);
        break;
      case 'recurring_review':
      case 'high_transport':
      case 'high_fees':
        context.go(AppRoute.transactions);
        break;
      default:
        context.go(AppRoute.savings);
    }
  }
}
