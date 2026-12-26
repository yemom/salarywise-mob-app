import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/services/sms_native_service.dart';
import '../sms_integration_service.dart';
import '../sms_parser.dart';

/// SMS Integration management screen.
///
/// Shows permission status, supported providers, pending transactions count,
/// and controls to enable/disable SMS integration and delete imported data.
class SmsIntegrationScreen extends ConsumerStatefulWidget {
  const SmsIntegrationScreen({super.key});

  @override
  ConsumerState<SmsIntegrationScreen> createState() =>
      _SmsIntegrationScreenState();
}

class _SmsIntegrationScreenState extends ConsumerState<SmsIntegrationScreen>
    with WidgetsBindingObserver {
  bool _loading = true;
  List<Map<String, dynamic>> _providers = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await ref.read(smsIntegrationNotifierProvider.notifier).refreshStatus();
    final providers =
        await ref.read(smsIntegrationServiceProvider).getSupportedProviders();
    if (!mounted) return;
    setState(() {
      _providers = providers;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(smsIntegrationNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('SMS Integration')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _StatusCard(state: state),
                const SizedBox(height: 16),
                _SectionTitle('Permission & consent'),
                _Card(
                  children: [
                    ListTile(
                      leading: Icon(
                        state.smsPermissionGranted
                            ? Icons.check_circle
                            : Icons.error_outline,
                        color: state.smsPermissionGranted
                            ? AppColors.lightSuccess
                            : AppColors.lightWarning,
                      ),
                      title: const Text('Receive incoming SMS (RECEIVE_SMS)'),
                      subtitle: Text(state.smsPermissionGranted
                          ? 'Granted — live transaction detection active'
                          : state.receiveStatus == 'permanentlyDenied'
                              ? 'Permanently denied — open Android Settings to enable'
                              : 'Needed to detect new bank/Telebirr SMS automatically'),
                      trailing: state.smsPermissionGranted
                          ? null
                          : TextButton(
                              onPressed: () async {
                                if (state.receiveStatus == 'permanentlyDenied') {
                                  await SmsNativeService.instance.openAppSettings();
                                  return;
                                }
                                final result = await SmsNativeService.instance
                                    .requestPermission();
                                if (!context.mounted) return;
                                if (result['granted'] != true) {
                                  final st = result['status']?.toString() ?? 'denied';
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(st == 'permanentlyDenied'
                                        ? 'RECEIVE_SMS denied. Open Settings to enable, or use Manual SMS import.'
                                        : 'RECEIVE_SMS was not granted. You can still use Manual SMS import.'),
                                  ));
                                }
                                await _load();
                              },
                              child: Text(
                                state.receiveStatus == 'permanentlyDenied'
                                    ? 'Open Settings'
                                    : 'Grant',
                              ),
                            ),
                    ),
                    ListTile(
                      leading: Icon(
                        state.readSmsGranted
                            ? Icons.check_circle
                            : Icons.info_outline,
                        color: state.readSmsGranted
                            ? AppColors.lightSuccess
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      title: const Text('Read existing inbox (READ_SMS, optional)'),
                      subtitle: Text(state.readSmsGranted
                          ? 'Granted — inbox scan available'
                          : state.readStatus == 'permanentlyDenied'
                              ? 'Denied — open Settings if you want inbox scanning, or use Manual import'
                              : 'Optional: only needed to scan older SMS already in your inbox'),
                      trailing: state.readSmsGranted
                          ? null
                          : TextButton(
                              onPressed: () async {
                                if (state.readStatus == 'permanentlyDenied') {
                                  await SmsNativeService.instance.openAppSettings();
                                  return;
                                }
                                final result = await SmsNativeService.instance
                                    .requestReadInboxPermission();
                                if (!context.mounted) return;
                                if (result['granted'] != true) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                    content: Text('READ_SMS not granted. Manual SMS import remains available.'),
                                  ));
                                }
                                await _load();
                              },
                              child: Text(
                                state.readStatus == 'permanentlyDenied'
                                    ? 'Open Settings'
                                    : 'Grant',
                              ),
                            ),
                    ),
                    ListTile(
                      leading: Icon(
                        state.notificationPermissionGranted
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        color: state.notificationPermissionGranted
                            ? AppColors.lightSuccess
                            : AppColors.lightWarning,
                      ),
                      title: const Text('Notifications permission'),
                      subtitle: Text(state.notificationPermissionGranted
                          ? 'Granted — alerts and low-balance warnings enabled'
                          : 'Not granted — alerts will only appear in Notification Center'),
                      trailing: state.notificationPermissionGranted
                          ? null
                          : TextButton(
                              onPressed: () async {
                                final res = await SmsNativeService.instance
                                    .requestNotificationPermission();
                                if (res['granted'] != true &&
                                    res['status'] == 'permanentlyDenied') {
                                  await SmsNativeService.instance.openAppSettings();
                                }
                                await _load();
                              },
                              child: const Text('Allow'),
                            ),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.sms_outlined),
                      title: const Text('Enable SMS integration'),
                      subtitle: const Text(
                          'Automatically detect supported financial SMS messages'),
                      value: state.smsEnabled,
                      onChanged: (value) async {
                        if (value) {
                          final ok = await SmsNativeService.instance
                              .checkPermission();
                          if (!ok) {
                            await SmsNativeService.instance.requestPermission();
                          }
                          await ref
                              .read(smsIntegrationServiceProvider)
                              .enable();
                        } else {
                          await ref
                              .read(smsIntegrationServiceProvider)
                              .disable();
                        }
                        await _load();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionTitle('Import & review'),
                _Card(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.download_outlined),
                      title: const Text('Import existing inbox SMS'),
                      subtitle: const Text(
                          'Scan supported bank SMS already on your device (requires READ_SMS permission).'),
                      onTap: () async {
                        final status = await SmsNativeService.instance.getPermissionStatus();
                        final canRead = status['canReadInbox'] == true;
                        if (!canRead) {
                          final req = await SmsNativeService.instance.requestReadInboxPermission();
                          if (req['canReadInbox'] != true && req['granted'] != true) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('READ_SMS permission not granted. You can use Manual import instead.'),
                            ));
                            await _load();
                            return;
                          }
                        }
                        final summary = await ref.read(smsIntegrationServiceProvider).importExistingInbox(limit: 300);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Scanned ${summary['scanned'] ?? 0}, detected ${summary['detected'] ?? 0}, duplicates ${summary['duplicates'] ?? 0}.'),
                        ));
                        await _load();
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.paste_outlined),
                      title: const Text('Manual SMS import'),
                      subtitle: const Text('Paste an SMS message when direct SMS access is unavailable.'),
                      onTap: () => _showManualImport(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.sync_problem_outlined),
                      title: const Text('Recover queued SMS'),
                      subtitle: const Text('Drain any pending SMS persisted while the app was backgrounded.'),
                      onTap: () async {
                        await ref.read(smsIntegrationServiceProvider).drainNow();
                        if (!context.mounted) return;
                        await _load();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('SMS queue recovery completed.'),
                        ));
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.inbox_outlined),
                      title: const Text('Pending review & failed messages'),
                      subtitle: Text(
                          '${state.pendingCount} pending • ${state.deadLetterCount} needing attention'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoute.smsReview),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionTitle('Supported providers'),
                _Card(
                  children: [
                    for (final p in _providers)
                      SwitchListTile(
                        title: Text(p['name'] as String? ?? 'Unknown'),
                        subtitle: Text((p['supported'] == true)
                            ? 'Parser available (verified format)'
                            : 'Coming soon (needs verified SMS format)'),
                        value: (p['enabled'] as bool?) ?? false,
                        onChanged: (p['supported'] == true)
                            ? (value) async {
                                await ref
                                    .read(smsIntegrationServiceProvider)
                                    .setProviderEnabled(
                                        p['id'] as String, value);
                                await _load();
                              }
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionTitle('Privacy & data'),
                _Card(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.privacy_tip_outlined),
                      title: Text('Local-only parsing'),
                      subtitle: Text(
                          'SMS messages are parsed on your device. No SMS content is uploaded. '
                          'Only confirmed transaction details may be synced to your account.'),
                    ),
                    ListTile(
                      leading: Icon(Icons.delete_outline,
                          color: theme.colorScheme.error),
                      title: Text('Delete pending SMS data',
                          style: TextStyle(color: theme.colorScheme.error)),
                      subtitle: const Text(
                          'Removes all pending (unreviewed) imported SMS transactions.'),
                      onTap: () => _confirmDeletePending(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Note: OTPs, verification codes, and personal messages are never processed as financial transactions.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _showManualImport(BuildContext context) async {
    final senderController = TextEditingController(text: 'CBE');
    final bodyController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Manual SMS import'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Paste a supported bank SMS message. It will be parsed locally and queued for review.'),
              const SizedBox(height: 12),
              TextField(
                controller: senderController,
                decoration: const InputDecoration(labelText: 'Sender (e.g. CBE, 127, telebirr)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bodyController,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(labelText: 'SMS message body'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Import')),
        ],
      ),
    );
    if (ok != true) return;
    final result = await ref.read(smsIntegrationServiceProvider).processManualSms(
          sender: senderController.text.trim(),
          body: bodyController.text.trim(),
        );
    if (!context.mounted) return;
    final msg = result.isDuplicate
        ? 'Duplicate SMS transaction (already imported).'
        : result.status == SmsParseStatus.rejected
            ? 'Message not imported: ${result.rejectionReason ?? 'unsupported format'}'
            : 'SMS parsed and queued for review.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    await _load();
  }

  Future<void> _confirmDeletePending(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete pending SMS data?'),
        content: const Text(
            'This removes all pending imported SMS transactions that have not been confirmed. '
            'Confirmed transactions already in your ledger are not affected.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(smsIntegrationServiceProvider).disable(deletePendingData: true);
    // Re-enable if it was enabled (only clear data, keep setting) - but simpler to keep disabled state.
    await _load();
  }
}

class _StatusCard extends StatelessWidget {
  final SmsIntegrationState state;
  const _StatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = state.smsEnabled && state.smsPermissionGranted;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: enabled ? AppColors.stitchSuccessSoft : AppColors.stitchWarningSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stitchBorder),
      ),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.sms : Icons.sms_failed_outlined,
            color: enabled ? AppColors.lightSuccess : AppColors.lightWarning,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enabled ? 'SMS integration active' : 'SMS integration inactive',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  enabled
                      ? 'Supported financial SMS messages will be detected automatically.'
                      : 'Enable SMS integration to auto-detect Telebirr transactions.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stitchBorder),
      ),
      child: Column(children: children),
    );
  }
}
