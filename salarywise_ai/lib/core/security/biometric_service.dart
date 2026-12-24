
import 'package:local_auth/local_auth.dart';
import 'package:salarywise_ai/core/services/secure_storage_service.dart';

/// Optional biometric authentication (fingerprint / face ID).
class BiometricService {
  BiometricService._internal();

  static final BiometricService _instance = BiometricService._internal();

  factory BiometricService() => _instance;

  final LocalAuthentication _auth = LocalAuthentication();
  final SecureStorageService _storage = SecureStorageService();

  /// Whether the device supports biometric authentication.
  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  /// List of available biometric types.
  Future<List<BiometricType>> availableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return const [];
    }
  }

  /// Whether biometric auth is enabled in settings.
  Future<bool> isEnabled() async => _storage.isBiometricEnabled();

  /// Enable or disable biometric auth.
  Future<void> setEnabled(bool enabled) async {
    await _storage.setBiometricEnabled(enabled);
  }

  /// Authenticate the user using biometrics.
  ///
  /// Returns true on success, false on failure/cancel.
  Future<bool> authenticate({String reason = 'Authenticate to access SalaryWise AI'}) async {
    if (!(await isEnabled())) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}

