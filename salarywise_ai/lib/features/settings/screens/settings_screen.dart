
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/salarywise_database.dart';
import '../../../core/network/api_config.dart';
import '../../../core/providers/analysis_providers.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/providers/auth_providers.dart';
import '../../auth/session_controller.dart';

/// App settings: theme, currency, thresholds, security, sync and data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settingsAsync = ref.watch(settingsStreamProvider);
    final lock = ref.watch(appLockProvider);
    final currency = ref.watch(currencyCodeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: settingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Settings unavailable: $e')),
          data: (rows) {
            final settings = rows.isEmpty ? null : rows.first;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SectionHeader(title: 'Preferences'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: const Text('Theme'),
                        subtitle: Text(settings?.themeMode ?? 'system'),
                        trailing: DropdownButton<String>(
                          value: settings?.themeMode ?? 'system',
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'system', child: Text('System')),
                            DropdownMenuItem(value: 'light', child: Text('Light')),
                            DropdownMenuItem(value: 'dark', child: Text('Dark')),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            ref.read(databaseProvider).upsertSettings(
                                SettingsCompanion(themeMode: Value(value)));
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.payments_outlined),
                        title: const Text('Currency'),
                        trailing: DropdownButton<String>(
                          value: currency,
                          underline: const SizedBox.shrink(),
                          items: AppCurrencies.all
                              .map((c) => DropdownMenuItem(
                                  value: c.code, child: Text(c.code)))
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            ref.read(databaseProvider).upsertSettings(
                                SettingsCompanion(currency: Value(value)));
                          },
                        ),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text('Notifications'),
                        value: settings?.notificationEnabled ?? true,
                        onChanged: (value) {
                          ref.read(databaseProvider).upsertSettings(
                              SettingsCompanion(notificationEnabled: Value(value)));
                        },
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.visibility_off_outlined),
                        title: const Text('Show amounts in notifications'),
                        subtitle: const Text(
                            'Off by default to protect lock-screen privacy'),
                        value: settings?.showAmountsInNotifications ?? false,
                        onChanged: (value) {
                          ref.read(databaseProvider).upsertSettings(
                              SettingsCompanion(
                                  showAmountsInNotifications: Value(value)));
                        },
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'Alerts'),
                AppCard(
                  child: Column(
                    children: [
                      _ThresholdSlider(
                        label: 'Warning threshold',
                        value: settings?.warningThreshold ?? 70,
                        color: const Color(0xFFF59E0B),
                        onChanged: (value) {
                          ref.read(databaseProvider).upsertSettings(
                              SettingsCompanion(warningThreshold: Value(value)));
                        },
                      ),
                      _ThresholdSlider(
                        label: 'Critical threshold',
                        value: settings?.criticalThreshold ?? 95,
                        color: theme.colorScheme.error,
                        onChanged: (value) {
                          ref.read(databaseProvider).upsertSettings(
                              SettingsCompanion(criticalThreshold: Value(value)));
                        },
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.savings_outlined),
                        title: const Text('Monthly savings target'),
                        subtitle: Text(Formatters.money(
                            settings?.monthlySavingsTarget ?? 0, currency)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _editSavingsTarget(context, ref, settings),
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'Security'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          lock.biometricEnabled
                              ? Icons.verified_user_outlined
                              : Icons.fingerprint,
                          color: lock.biometricEnabled
                              ? Colors.green
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        title: const Text('Biometric Authentication'),
                        subtitle: Text(_biometricStatusText(lock)),
                        trailing: Switch(
                          value: lock.biometricEnabled,
                          onChanged: (value) async {
                            if (value) {
                              await _enableBiometricsFlow(context, ref);
                            } else {
                              await ref
                                  .read(appLockProvider.notifier)
                                  .deactivateBiometrics();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Biometric authentication disabled. PIN lock remains active.'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.timer_outlined),
                        title: const Text('Auto-lock timeout'),
                        subtitle: Text(
                            _timeoutLabel(lock.autoLockTimeoutSeconds)),
                        trailing: DropdownButton<int>(
                          value: const [0, 30, 60, 300]
                                  .contains(lock.autoLockTimeoutSeconds)
                              ? lock.autoLockTimeoutSeconds
                              : 60,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(
                                value: 0, child: Text('Immediately')),
                            DropdownMenuItem(
                                value: 30, child: Text('30 seconds')),
                            DropdownMenuItem(
                                value: 60, child: Text('1 minute')),
                            DropdownMenuItem(
                                value: 300, child: Text('5 minutes')),
                          ],
                          onChanged: (val) {
                            if (val == null) return;
                            ref
                                .read(appLockProvider.notifier)
                                .setAutoLockTimeoutSeconds(val);
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.pin_outlined),
                        title: const Text('PIN fallback'),
                        subtitle: Text(lock.hasPin
                            ? 'Configured — available when biometrics fail or are cancelled'
                            : 'Not configured yet'),
                      ),
                      if (lock.lastAuthenticatedAt != null)
                        ListTile(
                          leading: const Icon(Icons.history_outlined),
                          title: const Text('Last authentication'),
                          subtitle: Text(
                              Formatters.shortDate(lock.lastAuthenticatedAt!)),
                        ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'SMS Integration'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.sms_outlined),
                        title: const Text('SMS transaction detection'),
                        subtitle: const Text(
                            'Auto-detect Telebirr and bank transactions from SMS'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/sms-integration'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.inbox_outlined),
                        title: const Text('Review pending SMS transactions'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/sms-review'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.paste_outlined),
                        title: const Text('Manual SMS import (paste)'),
                        subtitle: const Text('Import without SMS permission'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/sms-manual-import'),
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'Sync & server'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.cloud_sync_outlined),
                        title: const Text('Sync now'),
                        subtitle: Text(ApiConfig.baseUrl),
                        onTap: () async {
                          final status = await ref.read(syncServiceProvider).syncNow();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Sync status: ${status.name}')));
                          }
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.login),
                        title: const Text('Sign in / create account'),
                        onTap: () => context.push('/login'),
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'AI analysis'),
                AppCard(
                  child: Column(
                    children: [
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.auto_awesome),
                        title: Text('10-day financial analysis'),
                        subtitle: Text(
                            'Runs automatically every 10 days; you can run it now.'),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final summary = await ref
                                .read(analysisRunnerProvider)
                                .run(force: true);
                            messenger.showSnackBar(SnackBar(
                                content: Text(summary ??
                                    'Analysis needs financial data first')));
                          },
                          child: const Text('Run analysis now'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'Data'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.delete_forever,
                            color: theme.colorScheme.error),
                        title: Text('Reset app data',
                            style: TextStyle(color: theme.colorScheme.error)),
                        subtitle: const Text(
                            'Deletes local records and returns to onboarding'),
                        onTap: () => _confirmReset(context, ref),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editSavingsTarget(
      BuildContext context, WidgetRef ref, Setting? settings) async {
    final controller = TextEditingController(
      text: settings == null
          ? ''
          : (settings.monthlySavingsTarget / 100).toStringAsFixed(2),
    );
    final currency = ref.read(currencyCodeProvider);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Monthly savings target',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(labelText: 'Amount ($currency)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final minor = Formatters.parseAmountToMinor(controller.text);
                  if (minor == null) return;
                  await ref.read(databaseProvider).upsertSettings(
                      SettingsCompanion(monthlySavingsTarget: Value(minor)));
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset app data?'),
        content: const Text(
            'This deletes all local financial records and returns to onboarding. '
            'Records already synced to the server are not deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed != true) return;
    final db = ref.read(databaseProvider);
    await db.clearPendingOperations();
    await db.transaction(() async {
      await db.delete(db.income).go();
      await db.delete(db.expenses).go();
      await db.delete(db.savings).go();
      await db.delete(db.savingsGoals).go();
      await db.delete(db.budgets).go();
      await db.delete(db.financialAnalysis).go();
      await db.delete(db.appNotifications).go();
      await db.delete(db.expenseCategories).go();
      await db.delete(db.users).go();
      await db.delete(db.settings).go();
    });
    await SecureStorageService().clearAll();
    ref.read(sessionProvider.notifier).reset();
  }

  static String _biometricStatusText(AppLockState lock) {
    if (lock.biometricEnabled) {
      final methods = <String>[
        if (lock.hasFingerprint) 'Fingerprint',
        if (lock.hasFace) 'Face',
      ];
      final suffix = methods.isEmpty ? 'Biometric' : methods.join(' / ');
      return 'Enabled ($suffix) — OS-protected';
    }
    switch (lock.availability) {
      case BiometricAvailability.available:
        return 'Available — tap to verify and enable';
      case BiometricAvailability.notEnrolled:
        return 'No biometrics enrolled in device settings';
      case BiometricAvailability.unavailable:
        return 'Biometric hardware unavailable on this device';
    }
  }

  static String _timeoutLabel(int seconds) {
    switch (seconds) {
      case 0:
        return 'Lock immediately when backgrounded';
      case 30:
        return 'Lock after 30 seconds in background';
      case 300:
        return 'Lock after 5 minutes in background';
      case 60:
      default:
        return 'Lock after 1 minute in background';
    }
  }

  Future<void> _enableBiometricsFlow(BuildContext context, WidgetRef ref) async {
    await ref.read(appLockProvider.notifier).load();
    if (!context.mounted) return;
    final lock = ref.read(appLockProvider);

    if (lock.availability == BiometricAvailability.unavailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Biometric authentication is unavailable on this device.'),
        ),
      );
      return;
    }
    if (lock.availability == BiometricAvailability.notEnrolled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'No fingerprint or face is enrolled. Add one in Android Settings first.'),
        ),
      );
      return;
    }

    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enable Biometric Security'),
        content: const Text(
          'Protect your financial information with your device\'s biometric security.\n\n'
          'Your fingerprint or facial biometric data remains securely managed by your device. '
          'SalaryWise AI does not store biometric images or templates.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Verify & Enable'),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return;

    final result = await ref.read(appLockProvider.notifier).activateBiometrics();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? 'Biometric authentication enabled.'
              : (result.message ?? 'Biometric verification did not succeed.'),
        ),
      ),
    );
  }
}

class _ThresholdSlider extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final ValueChanged<int> onChanged;

  const _ThresholdSlider({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text('$value%', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 10,
          max: 100,
          divisions: 18,
          activeColor: color,
          label: '$value%',
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}
