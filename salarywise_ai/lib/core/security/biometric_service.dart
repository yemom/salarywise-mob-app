import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:salarywise_ai/core/services/secure_storage_service.dart';

/// Availability state of platform biometric authentication.
enum BiometricAvailability {
  available,
  notEnrolled,
  unavailable,
}

/// Structured result of a biometric authentication attempt.
class BiometricAuthResult {
  final bool success;
  final String? errorCode;
  final String? message;
  final bool enrollmentChangedOrInvalidated;

  const BiometricAuthResult({
    required this.success,
    this.errorCode,
    this.message,
    this.enrollmentChangedOrInvalidated = false,
  });
}

/// Abstract gateway over [LocalAuthentication] so biometric flows can be
/// unit-tested without platform channels.
abstract class BiometricAuthGateway {
  Future<bool> isDeviceSupported();
  Future<bool> canCheckBiometrics();
  Future<List<BiometricType>> getAvailableBiometrics();
  Future<bool> authenticate({required String localizedReason});
}

class _DefaultBiometricAuthGateway implements BiometricAuthGateway {
  _DefaultBiometricAuthGateway(this._auth);
  final LocalAuthentication _auth;

  @override
  Future<bool> isDeviceSupported() => _auth.isDeviceSupported();

  @override
  Future<bool> canCheckBiometrics() => _auth.canCheckBiometrics;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() =>
      _auth.getAvailableBiometrics();

  @override
  Future<bool> authenticate({required String localizedReason}) =>
      _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
}

/// Optional biometric authentication (fingerprint / face ID).
///
/// Uses the operating system's native BiometricPrompt / Keychain protection.
/// SalaryWise AI never stores biometric images, templates, or secrets.
class BiometricService {
  BiometricService._internal({
    BiometricAuthGateway? gateway,
    SecureStorageService? storage,
  })  : _gateway = gateway ?? _DefaultBiometricAuthGateway(LocalAuthentication()),
        _storage = storage ?? SecureStorageService();

  static final BiometricService _instance = BiometricService._internal();

  factory BiometricService({
    BiometricAuthGateway? gateway,
    SecureStorageService? storage,
  }) {
    if (gateway != null || storage != null) {
      return BiometricService._internal(gateway: gateway, storage: storage);
    }
    return _instance;
  }

  final BiometricAuthGateway _gateway;
  final SecureStorageService _storage;

  /// Whether the device supports biometric authentication.
  Future<bool> isDeviceSupported() async {
    try {
      final supported = await _gateway.isDeviceSupported();
      final canCheck = await _gateway.canCheckBiometrics();
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  /// List of available biometric types (fingerprint, face, strong, weak).
  Future<List<BiometricType>> availableBiometrics() async {
    try {
      return await _gateway.getAvailableBiometrics();
    } catch (_) {
      return const [];
    }
  }

  /// Detailed availability check distinguishing hardware support vs enrollment.
  Future<BiometricAvailability> checkAvailability() async {
    try {
      final supported = await _gateway.isDeviceSupported();
      if (!supported) return BiometricAvailability.unavailable;
      final canCheck = await _gateway.canCheckBiometrics();
      if (!canCheck) return BiometricAvailability.unavailable;
      final types = await _gateway.getAvailableBiometrics();
      if (types.isEmpty) return BiometricAvailability.notEnrolled;
      return BiometricAvailability.available;
    } catch (_) {
      return BiometricAvailability.unavailable;
    }
  }

  /// Whether biometric auth is enabled in secure storage.
  Future<bool> isEnabled() async => _storage.isBiometricEnabled();

  /// Enable or disable biometric auth in secure storage.
  Future<void> setEnabled(bool enabled) async {
    await _storage.setBiometricEnabled(enabled);
  }

  Future<int> getAutoLockTimeoutSeconds() =>
      _storage.getAutoLockTimeoutSeconds();

  Future<void> setAutoLockTimeoutSeconds(int seconds) =>
      _storage.setAutoLockTimeoutSeconds(seconds);

  Future<DateTime?> getLastAuthenticatedAt() => _storage.getLastAuthAt();

  Future<void> recordAuthenticatedNow([DateTime? now]) =>
      _storage.setLastAuthAt(now ?? DateTime.now());

  /// Verify biometric authentication to activate biometric security.
  /// Only enables the setting if the OS prompt succeeds.
  Future<BiometricAuthResult> authenticateForActivation() async {
    final availability = await checkAvailability();
    if (availability == BiometricAvailability.unavailable) {
      return const BiometricAuthResult(
        success: false,
        errorCode: 'NotAvailable',
        message: 'Biometric hardware is unavailable on this device.',
      );
    }
    if (availability == BiometricAvailability.notEnrolled) {
      return const BiometricAuthResult(
        success: false,
        errorCode: 'NotEnrolled',
        message: 'No fingerprint or face is enrolled in device settings.',
      );
    }
    final result = await authenticateWithResult(
      reason: 'Verify your fingerprint or face to enable biometric unlock',
      requireEnabled: false,
    );
    if (result.success) {
      await setEnabled(true);
      await recordAuthenticatedNow();
    }
    return result;
  }

  /// Authenticate the user using biometrics (legacy bool convenience).
  Future<bool> authenticate({
    String reason = 'Authenticate to access SalaryWise AI',
  }) async {
    final res = await authenticateWithResult(reason: reason);
    return res.success;
  }

  /// Authenticate the user and return a structured result with error handling.
  Future<BiometricAuthResult> authenticateWithResult({
    String reason = 'Authenticate to access SalaryWise AI',
    bool requireEnabled = true,
  }) async {
    if (requireEnabled && !(await isEnabled())) {
      return const BiometricAuthResult(
        success: false,
        errorCode: 'Disabled',
        message: 'Biometric authentication is not enabled.',
      );
    }
    try {
      final ok = await _gateway.authenticate(localizedReason: reason);
      if (ok) {
        await recordAuthenticatedNow();
        return const BiometricAuthResult(success: true);
      }
      return const BiometricAuthResult(
        success: false,
        errorCode: 'CancelledOrFailed',
        message: 'Biometric authentication was cancelled or did not match. Use your PIN or try again.',
      );
    } on PlatformException catch (e) {
      final code = e.code;
      final invalidated = code == 'NotEnrolled' ||
          code == 'PasscodeNotSet' ||
          code == 'biometric_not_enrolled';
      if (invalidated && requireEnabled) {
        // Require user to re-verify when enrolled biometrics were removed.
        await setEnabled(false);
      }
      return BiometricAuthResult(
        success: false,
        errorCode: code,
        message: _friendlyErrorMessage(code, e.message),
        enrollmentChangedOrInvalidated: invalidated,
      );
    } catch (_) {
      return const BiometricAuthResult(
        success: false,
        errorCode: 'Unknown',
        message: 'Biometric authentication failed. Please use your PIN.',
      );
    }
  }

  static String _friendlyErrorMessage(String code, String? fallback) {
    switch (code) {
      case 'NotEnrolled':
      case 'biometric_not_enrolled':
        return 'No biometrics are enrolled on this device. Please use your PIN.';
      case 'NotAvailable':
        return 'Biometric authentication is unavailable. Please use your PIN.';
      case 'LockedOut':
        return 'Too many failed attempts. Try again later or use your PIN.';
      case 'PermanentlyLockedOut':
        return 'Biometric unlock is locked by your device. Unlock with your PIN.';
      case 'PasscodeNotSet':
        return 'Device screen lock is not set. Please use your PIN.';
      default:
        return fallback ?? 'Biometric authentication failed. Please try again or use your PIN.';
    }
  }
}
