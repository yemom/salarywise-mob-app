
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../auth/session_controller.dart';

/// Splash screen: loads persisted session state and lets the router redirect.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sessionProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.stitchNavy,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.account_balance_wallet_rounded,
                  size: 42, color: Colors.white),
            ),
            const SizedBox(height: 24),
            Text('SalaryWise AI', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text('Your intelligent salary assistant',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
