
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/security/pin_service.dart';
import '../../../core/services/secure_storage_service.dart';

final pinServiceProvider = Provider<PinService>((ref) => PinService());
final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

/// App lock state (PIN / biometrics).
class AppLockState {
  final bool unlocked;
  final bool hasPin;
  final bool biometricEnabled;
  final String? error;

  const AppLockState({
    this.unlocked = false,
    this.hasPin = false,
    this.biometricEnabled = false,
    this.error,
  });

  AppLockState copyWith({
    bool? unlocked,
    bool? hasPin,
    bool? biometricEnabled,
    String? error,
  }) {
    return AppLockState(
      unlocked: unlocked ?? this.unlocked,
      hasPin: hasPin ?? this.hasPin,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      error: error,
    );
  }
}

class AppLockController extends StateNotifier<AppLockState> {
  AppLockController(this._pin, this._biometric) : super(const AppLockState());

  final PinService _pin;
  final BiometricService _biometric;

  Future<void> load() async {
    final hasPin = await _pin.hasPin();
    final biometricEnabled = await _biometric.isEnabled();
    state = state.copyWith(hasPin: hasPin, biometricEnabled: biometricEnabled);
  }

  Future<bool> unlockWithPin(String pin) async {
    final ok = await _pin.verifyPin(pin);
    if (ok) {
      state = state.copyWith(unlocked: true);
    } else {
      state = state.copyWith(error: 'Incorrect PIN');
    }
    return ok;
  }

  Future<bool> unlockWithBiometrics() async {
    final ok = await _biometric.authenticate();
    if (ok) state = state.copyWith(unlocked: true);
    return ok;
  }

  Future<bool> setUpPin(String pin) async {
    final ok = await _pin.setPin(pin);
    if (ok) state = state.copyWith(hasPin: true, unlocked: true);
    return ok;
  }

  Future<bool> changePin(String currentPin, String newPin) async {
    final ok = await _pin.changePin(currentPin, newPin);
    return ok;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _biometric.setEnabled(enabled);
    state = state.copyWith(biometricEnabled: enabled);
  }

  void lock() => state = state.copyWith(unlocked: false);
}

final appLockProvider =
    StateNotifierProvider<AppLockController, AppLockState>((ref) {
  return AppLockController(
    ref.watch(pinServiceProvider),
    ref.watch(biometricServiceProvider),
  );
});

/// Whether onboarding has already been completed (async, cached at startup).
final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  return SecureStorageService().isOnboardingComplete();
});
