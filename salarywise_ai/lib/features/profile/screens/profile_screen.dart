
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.secondary.withValues(alpha: 0.15),
                    child: Icon(Icons.person, size: 30, color: theme.colorScheme.secondary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? 'SalaryWise user',
                            style: theme.textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          user?.salaryAmount == null
                              ? 'No salary set'
                              : 'Monthly salary: ${Formatters.money(user!.salaryAmount!, currency)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => context.push(AppRoute.settings),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.sync,
                      color: pending > 0
                          ? theme.colorScheme.tertiary
                          : const Color(0xFF10B981)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sync', style: theme.textTheme.titleMedium),
                        Text(
                          pending == 0
                              ? 'All records saved on this device'
                              : '$pending record(s) waiting to sync',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.read(syncServiceProvider).syncNow(),
                    child: const Text('Sync now'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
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
                      title: 'Budgets',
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
                      icon: Icons.auto_awesome,
                      title: 'AI recommendations',
                      onTap: () => context.push(AppRoute.recommendations)),
                  _MenuTile(
                      icon: Icons.picture_as_pdf_outlined,
                      title: 'Reports & exports',
                      onTap: () => context.push(AppRoute.reports)),
                  _MenuTile(
                      icon: Icons.notifications_none,
                      title: 'Notifications',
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
