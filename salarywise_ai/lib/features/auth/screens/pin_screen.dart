
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_providers.dart';
import '../../auth/session_controller.dart';

/// PIN entry: creates a PIN on first run, unlocks afterwards.
/// Biometric unlock is offered when enabled.
class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key});

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen> {
  final List<int> _digits = [];
  int? _firstPin;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(appLockProvider.notifier).load();
      if (!mounted) return;
      final lock = ref.read(appLockProvider);
      if (lock.hasPin && lock.biometricEnabled) {
        _tryBiometrics();
      }
    });
  }

  Future<void> _tryBiometrics() async {
    final ok = await ref.read(appLockProvider.notifier).unlockWithBiometrics();
    if (ok && mounted) {
      ref.read(sessionProvider.notifier).unlock();
    }
  }

  void _onDigit(int digit) {
    if (_digits.length >= AppConstants.pinLength || _busy) return;
    setState(() {
      _digits.add(digit);
      _error = null;
    });
    if (_digits.length == AppConstants.pinLength) {
      _submit();
    }
  }

  void _onBackspace() {
    if (_digits.isEmpty) return;
    setState(() => _digits.removeLast());
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final pin = _digits.join();
    final lock = ref.read(appLockProvider);
    if (lock.hasPin) {
      final ok = await ref.read(appLockProvider.notifier).unlockWithPin(pin);
      if (ok) {
        ref.read(sessionProvider.notifier).unlock();
      } else {
        setState(() {
          _error = 'Incorrect PIN. Try again.';
          _digits.clear();
        });
      }
    } else {
      if (_firstPin == null) {
        setState(() {
          _firstPin = int.parse(pin);
          _digits.clear();
          _error = null;
        });
      } else if (_firstPin == int.parse(pin)) {
        final ok = await ref.read(appLockProvider.notifier).setUpPin(pin);
        if (ok) ref.read(sessionProvider.notifier).unlock();
      } else {
        setState(() {
          _firstPin = null;
          _digits.clear();
          _error = 'PINs do not match. Try again.';
        });
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  String get _title {
    final hasPin = ref.watch(appLockProvider).hasPin;
    if (!hasPin) {
      return _firstPin == null ? 'Create your PIN' : 'Confirm your PIN';
    }
    return 'Enter your PIN';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final biometricEnabled = ref.watch(appLockProvider).biometricEnabled;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.lock_outline,
                  size: 36, color: theme.colorScheme.secondary),
            ),
            const SizedBox(height: 20),
            Text(_title, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'SalaryWise AI',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(AppConstants.pinLength, (index) {
                final filled = index < _digits.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.outline.withValues(alpha: 0.4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 24,
              child: _error == null
                  ? null
                  : Text(_error!,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.error)),
            ),
            const Spacer(),
            _Keypad(onDigit: _onDigit, onBackspace: _onBackspace),
            if (biometricEnabled)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextButton.icon(
                  onPressed: _tryBiometrics,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Use biometrics'),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(int digit) onDigit;
  final VoidCallback onBackspace;

  const _Keypad({required this.onDigit, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget key(Widget child, {VoidCallback? onTap}) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(40),
        child: SizedBox(
          width: 72,
          height: 64,
          child: Center(child: child),
        ),
      );
    }

    Widget digit(int value) => key(
          Text('$value', style: theme.textTheme.headlineMedium),
          onTap: () => onDigit(value),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            digit(1), digit(2), digit(3),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            digit(4), digit(5), digit(6),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            digit(7), digit(8), digit(9),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            const SizedBox(width: 72, height: 64),
            digit(0),
            key(
              Icon(Icons.backspace_outlined, color: theme.colorScheme.onSurface),
              onTap: onBackspace,
            ),
          ]),
        ],
      ),
    );
  }
}
