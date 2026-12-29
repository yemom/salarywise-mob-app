
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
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
    final res = await ref.read(appLockProvider.notifier).unlockWithBiometrics();
    if (!mounted) return;
    if (res.success) {
      ref.read(sessionProvider.notifier).unlock();
    } else if (res.message != null && res.errorCode != 'InProgress') {
      setState(() => _error = res.message);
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
    final biometricEnabled = ref.watch(appLockProvider).biometricEnabled;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.stitchNavy, Color(0xFF020617)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.stitchBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: AppColors.stitchBlue.withValues(alpha: 0.4)),
                ),
                child: const Icon(Icons.lock_rounded,
                    size: 30, color: Color(0xFF60A5FA)),
              ),
              const SizedBox(height: 20),
              Text(
                _title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter your 4-digit PIN or use biometrics',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(AppConstants.pinLength, (index) {
                  final filled = index < _digits.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? AppColors.stitchBlue
                          : const Color(0xFF334155),
                      border: Border.all(
                        color: filled
                            ? const Color(0xFF60A5FA)
                            : const Color(0xFF475569),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 22,
                child: _error == null
                    ? null
                    : Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFFCA5A5),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              const Spacer(),
              _Keypad(
                onDigit: _onDigit,
                onBackspace: _onBackspace,
                onBiometrics: biometricEnabled ? _tryBiometrics : null,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(int digit) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometrics;

  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
    this.onBiometrics,
  });

  @override
  Widget build(BuildContext context) {
    Widget key(Widget child, {VoidCallback? onTap, Color? bg}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Material(
          color: bg ?? const Color(0xFF1E293B),
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 68,
              height: 68,
              child: Center(child: child),
            ),
          ),
        ),
      );
    }

    Widget digit(int value) => key(
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () => onDigit(value),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            digit(1),
            digit(2),
            digit(3),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            digit(4),
            digit(5),
            digit(6),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            digit(7),
            digit(8),
            digit(9),
          ]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            onBiometrics != null
                ? key(
                    const Icon(Icons.fingerprint, color: Colors.white, size: 26),
                    onTap: onBiometrics,
                    bg: AppColors.stitchBlue,
                  )
                : const SizedBox(width: 68, height: 68),
            digit(0),
            key(
              const Icon(Icons.backspace_outlined,
                  color: Color(0xFF94A3B8), size: 22),
              onTap: onBackspace,
              bg: Colors.transparent,
            ),
          ]),
        ],
      ),
    );
  }
}
