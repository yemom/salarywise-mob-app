
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/common_widgets.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../income/providers/income_providers.dart';

/// User profile and shortcuts.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userAsync = ref.watch(currentUserProvider);
    final currency = ref.watch(currencyCodeProvider);
    final user = userAsync.value;
    final pending = ref.watch(pendingSyncCountProvider).value ?? 0;

    final name = user?.name ?? 'SalaryWise user';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
          children: [
            FinanceCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.stitchNavy,
                    child: Text(
                      initials.isEmpty ? 'SW' : initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          user?.salaryAmount == null
                              ? 'No salary set'
                              : 'Monthly salary: ${Formatters.money(user!.salaryAmount!, currency)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => context.push(AppRoute.settings),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Intelligence & Automation'),
            FinanceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_outlined,
                        color: AppColors.stitchBlue),
                    title: const Text('10-Day Auto Analysis'),
                    subtitle: const Text('Rolling cycle comparison & alerts'),
                    trailing: const AppBadge(
                        label: 'Active', color: AppColors.lightSuccess),
                    onTap: () => context.push(AppRoute.recommendations),
                  ),
                  ListTile(
                    leading: const Icon(Icons.payments_outlined),
                    title: const Text('Primary Currency'),
                    subtitle: const Text('Multi-currency support'),
                    trailing: AppBadge(
                        label: currency, color: AppColors.stitchBlue),
                    onTap: () => context.push(AppRoute.settings),
                  ),
                  ListTile(
                    leading: Icon(Icons.sync_rounded,
                        color: pending > 0
                            ? AppColors.lightWarning
                            : AppColors.lightSuccess),
                    title: const Text('Cloud & Offline Sync'),
                    subtitle: Text(
                      pending == 0
                          ? 'All records saved on this device'
                          : '$pending record(s) waiting to sync',
                    ),
                    trailing: TextButton(
                      onPressed: () => ref.read(syncServiceProvider).syncNow(),
                      child: const Text('Sync'),
                    ),
                  ),
                ],
              ),
            ),
            const SectionHeader(title: 'Security & Records'),
            FinanceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.fingerprint_rounded,
                    title: 'Biometric & PIN Lock',
                    onTap: () => context.push(AppRoute.settings),
                  ),
                  _MenuTile(
                    icon: Icons.picture_as_pdf_outlined,
                    title: 'Export Financial Reports (PDF / CSV)',
                    onTap: () => context.push(AppRoute.reports),
                  ),
                ],
              ),
            ),
            const SectionHeader(title: 'Financial Tools'),
            FinanceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuTile(
                      icon: Icons.south_west,
                      title: 'Income',
                      onTap: () => context.push(AppRoute.incomeList)),
                  _MenuTile(
                      icon: Icons.north_east,
                      title: 'Expenses',
                      onTap: () => context.push(AppRoute.expenseList)),
                  _MenuTile(
                      icon: Icons.pie_chart_outline,
                      title: 'Budgets & Reports',
                      onTap: () => context.push(AppRoute.budgets)),
                  _MenuTile(
                      icon: Icons.flag_outlined,
                      title: 'Savings goals',
                      onTap: () => context.push(AppRoute.savingsGoals)),
                  _MenuTile(
                      icon: Icons.bar_chart,
                      title: 'Analytics',
                      onTap: () => context.push(AppRoute.analytics)),
                  _MenuTile(
                      icon: Icons.insights,
                      title: 'Salary forecast',
                      onTap: () => context.push(AppRoute.forecast)),
                  _MenuTile(
                      icon: Icons.health_and_safety_outlined,
                      title: 'Financial health & risk score',
                      onTap: () => context.push(AppRoute.financialHealth)),
                  _MenuTile(
                      icon: Icons.auto_awesome,
                      title: 'AI recommendations',
                      onTap: () => context.push(AppRoute.recommendations)),
                  _MenuTile(
                      icon: Icons.notifications_none,
                      title: 'Smart Alerts',
                      onTap: () => context.push(AppRoute.notifications)),
                  _MenuTile(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      onTap: () => context.push(AppRoute.settings)),
                  _MenuTile(
                      icon: Icons.cloud_outlined,
                      title: 'Sign in for sync',
                      onTap: () => context.push('/login')),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text('SalaryWise AI v1.0.0',
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }
}
