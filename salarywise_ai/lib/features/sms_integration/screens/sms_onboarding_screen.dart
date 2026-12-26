import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/services/sms_native_service.dart';
import '../sms_integration_service.dart';

/// SMS integration onboarding screen.
///
/// Explains why SalaryWise AI needs SMS access, what data is read, how it is
/// used, and how the user can disable or delete imported data. No SMS content
/// is ever uploaded to a server; all parsing happens locally on the device.
class SmsOnboardingScreen extends ConsumerStatefulWidget {
  const SmsOnboardingScreen({super.key});

  @override
  ConsumerState<SmsOnboardingScreen> createState() => _SmsOnboardingScreenState();
}

class _SmsOnboardingScreenState extends ConsumerState<SmsOnboardingScreen> {
  int _page = 0;
  bool _permissionRequested = false;

  static const List<Map<String, String>> _pages = [
    {
      'title': 'Why SalaryWise needs SMS access',
      'body':
          'SalaryWise AI can automatically detect financial transactions from '
          'SMS notifications you receive from Telebirr and other supported '
          'Ethiopian banks. Instead of typing every expense by hand, the app '
          'reads incoming transaction SMS messages and turns them into '
          'structured records in your ledger.',
    },
    {
      'title': 'What we read',
      'body':
          'We only read SMS messages from supported financial institutions '
          '(for example, Telebirr). We look for transaction details such as '
          'the amount, date, recipient, reference number, and balance. '
          'We do not read personal messages, OTPs, or verification codes, and '
          'we never access your contacts or call log.',
    },
    {
      'title': 'What we do with your data',
      'body':
          'All SMS parsing happens locally on your phone. No SMS messages or '
          'transaction content is uploaded to SalaryWise servers or any '
          'third party. Only the structured transaction details you choose to '
          'confirm may be synced to your account, with your consent.',
    },
    {
      'title': 'Your control',
      'body':
          'You can turn SMS integration off at any time from Settings. When '
          'disabled, the app stops processing new SMS messages. You can also '
          'delete all imported SMS transactions. You remain in control of '
          'which transactions are confirmed into your ledger.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final page = _pages[_page];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Integration'),
        leading: _page == 0
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => context.pop(),
              ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      page['title']!,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      page['body']!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Page indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (i) => Container(
                          width: _page == i ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: _page == i
                                ? AppColors.stitchBlue
                                : AppColors.stitchBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom action bar
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (_page > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() => _page = _page - 1);
                            },
                            child: const Text('Back'),
                          ),
                        )
                      else
                        const Expanded(child: SizedBox()),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _page == _pages.length - 1
                              ? _grantPermission
                              : () {
                                  setState(() => _page = _page + 1);
                                },
                          child: Text(
                            _page == _pages.length - 1
                                ? 'Enable SMS Integration'
                                : 'Next',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_page == _pages.length - 1) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Not now - I will add transactions manually'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _grantPermission() async {
    if (_permissionRequested) return;
    setState(() => _permissionRequested = true);

    final granted = await SmsNativeService.instance.requestPermission();
    if (granted) {
      await SmsNativeService.instance.setSmsEnabled(true);
    }
    if (!mounted) return;
    await ref.read(smsIntegrationNotifierProvider.notifier).refreshStatus();
    if (granted) {
      context.go(AppRoute.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'SMS permission was not granted. You can still add transactions manually, '
            'or enable SMS integration later from Settings.',
          ),
        ),
      );
      context.go(AppRoute.home);
    }
  }
}
