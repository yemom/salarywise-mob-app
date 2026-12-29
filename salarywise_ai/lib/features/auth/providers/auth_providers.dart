import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/security/pin_service.dart';
import '../../../core/services/secure_storage_service.dart';

final pinServiceProvider = Provider<PinService>((ref) => PinService());
final biometricServiceProvider =
    Provider<BiometricService>((ref) => BiometricService());

/// App lock state (PIN / biometrics / auto-lock policy).
class AppLockState {
  final bool unlocked;
  final bool hasPin;
  final bool biometricEnabled;
  final BiometricAvailability availability;
  final List<BiometricType> availableTypes;
  final int autoLockTimeoutSeconds;
  final DateTime? lastAuthenticatedAt;
  final DateTime? backgroundedAt;
  final int failedBiometricAttempts;
  final String? error;

  const AppLockState({
    this.unlocked = false,
    this.hasPin = false,
    this.biometricEnabled = false,
    this.availability = BiometricAvailability.unavailable,
    this.availableTypes = const [],
    this.autoLockTimeoutSeconds = 60,
    this.lastAuthenticatedAt,
    this.backgroundedAt,
    this.failedBiometricAttempts = 0,
    this.error,
  });

  bool get hasFingerprint =>
      availableTypes.contains(BiometricType.fingerprint) ||
      availableTypes.contains(BiometricType.strong);

  bool get hasFace => availableTypes.contains(BiometricType.face);

  AppLockState copyWith({
    bool? unlocked,
    bool? hasPin,
    bool? biometricEnabled,
    BiometricAvailability? availability,
    List<BiometricType>? availableTypes,
    int? autoLockTimeoutSeconds,
    DateTime? lastAuthenticatedAt,
    DateTime? backgroundedAt,
    bool clearBackgroundedAt = false,
    int? failedBiometricAttempts,
    String? error,
  }) {
    return AppLockState(
      unlocked: unlocked ?? this.unlocked,
      hasPin: hasPin ?? this.hasPin,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      availability: availability ?? this.availability,
      availableTypes: availableTypes ?? this.availableTypes,
      autoLockTimeoutSeconds:
          autoLockTimeoutSeconds ?? this.autoLockTimeoutSeconds,
      lastAuthenticatedAt: lastAuthenticatedAt ?? this.lastAuthenticatedAt,
      backgroundedAt:
          clearBackgroundedAt ? null : (backgroundedAt ?? this.backgroundedAt),
      failedBiometricAttempts:
          failedBiometricAttempts ?? this.failedBiometricAttempts,
      error: error,
    );
  }
}

class AppLockController extends StateNotifier<AppLockState> {
  AppLockController(this._pin, this._biometric) : super(const AppLockState());

  final PinService _pin;
  final BiometricService _biometric;
  bool _biometricPromptActive = false;

  Future<void> load() async {
    final hasPin = await _pin.hasPin();
    final biometricEnabled = await _biometric.isEnabled();
    final availability = await _biometric.checkAvailability();
    final types = await _biometric.availableBiometrics();
    final timeout = await _biometric.getAutoLockTimeoutSeconds();
    final lastAuth = await _biometric.getLastAuthenticatedAt();
    state = state.copyWith(
      hasPin: hasPin,
      biometricEnabled: biometricEnabled,
      availability: availability,
      availableTypes: types,
      autoLockTimeoutSeconds: timeout,
      lastAuthenticatedAt: lastAuth,
    );
  }

  Future<bool> unlockWithPin(String pin) async {
    final ok = await _pin.verifyPin(pin);
    if (ok) {
      final now = DateTime.now();
      await _biometric.recordAuthenticatedNow(now);
      state = state.copyWith(
        unlocked: true,
        lastAuthenticatedAt: now,
        failedBiometricAttempts: 0,
        clearBackgroundedAt: true,
      );
    } else {
      state = state.copyWith(error: 'Incorrect PIN');
    }
    return ok;
  }

  Future<BiometricAuthResult> unlockWithBiometrics() async {
    if (_biometricPromptActive) {
      return const BiometricAuthResult(
        success: false,
        errorCode: 'InProgress',
        message: 'Authentication already in progress',
      );
    }
    _biometricPromptActive = true;
    try {
      final res = await _biometric.authenticateWithResult();
      if (res.success) {
        final now = DateTime.now();
        state = state.copyWith(
          unlocked: true,
          lastAuthenticatedAt: now,
          failedBiometricAttempts: 0,
          clearBackgroundedAt: true,
        );
      } else {
        state = state.copyWith(
          biometricEnabled: res.enrollmentChangedOrInvalidated
              ? false
              : state.biometricEnabled,
          failedBiometricAttempts: state.failedBiometricAttempts + 1,
          error: res.message,
        );
      }
      return res;
    } finally {
      _biometricPromptActive = false;
    }
  }

  /// Verify device biometrics before enabling biometric security.
  Future<BiometricAuthResult> activateBiometrics() async {
    final res = await _biometric.authenticateForActivation();
    final availability = await _biometric.checkAvailability();
    final types = await _biometric.availableBiometrics();
    if (res.success) {
      state = state.copyWith(
        biometricEnabled: true,
        availability: availability,
        availableTypes: types,
        lastAuthenticatedAt: DateTime.now(),
      );
    } else {
      state = state.copyWith(
        availability: availability,
        availableTypes: types,
        error: res.message,
      );
    }
    return res;
  }

  Future<void> deactivateBiometrics() async {
    await _biometric.setEnabled(false);
    state = state.copyWith(biometricEnabled: false);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (enabled) {
      await activateBiometrics();
    } else {
      await deactivateBiometrics();
    }
  }

  Future<void> setAutoLockTimeoutSeconds(int seconds) async {
    await _biometric.setAutoLockTimeoutSeconds(seconds);
    state = state.copyWith(autoLockTimeoutSeconds: seconds);
  }

  Future<bool> setUpPin(String pin) async {
    final ok = await _pin.setPin(pin);
    if (ok) {
      final now = DateTime.now();
      await _biometric.recordAuthenticatedNow(now);
      state = state.copyWith(
        hasPin: true,
        unlocked: true,
        lastAuthenticatedAt: now,
      );
    }
    return ok;
  }

  Future<bool> changePin(String currentPin, String newPin) async {
    final ok = await _pin.changePin(currentPin, newPin);
    return ok;
  }

  void lock() => state = state.copyWith(unlocked: false);

  /// Record when the app moved to background (ignoring active OS biometric prompts).
  void handleAppPaused([DateTime? now]) {
    if (_biometricPromptActive) return;
    if (!state.hasPin && !state.biometricEnabled) return;
    state = state.copyWith(backgroundedAt: now ?? DateTime.now());
  }

  /// Returns true if the app should lock upon returning to foreground.
  bool handleAppResumed([DateTime? now]) {
    if (_biometricPromptActive) return false;
    final bg = state.backgroundedAt;
    if (bg == null) return false;
    if (!state.hasPin && !state.biometricEnabled) {
      state = state.copyWith(clearBackgroundedAt: true);
      return false;
    }
    final elapsed = (now ?? DateTime.now()).difference(bg).inSeconds;
    if (elapsed >= state.autoLockTimeoutSeconds) {
      state = state.copyWith(unlocked: false, clearBackgroundedAt: true);
      return true;
    }
    state = state.copyWith(clearBackgroundedAt: true);
    return false;
  }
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
