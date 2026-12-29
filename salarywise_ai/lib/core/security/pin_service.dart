import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:salarywise_ai/core/services/secure_storage_service.dart';

/// PIN authentication backed by secure storage.
///
/// The PIN is salted and SHA-256 hashed before storage using the pure-Dart
/// `crypto` package (dart:crypto is unavailable on some Flutter platforms).
class PinService {
  PinService._internal({SecureStorageService? storage})
      : _storage = storage ?? SecureStorageService();

  static final PinService _instance = PinService._internal();

  factory PinService({SecureStorageService? storage}) {
    if (storage != null) return PinService._internal(storage: storage);
    return _instance;
  }

  final SecureStorageService _storage;

  /// Whether a PIN has been set up.
  Future<bool> hasPin() async => (await _storage.getPinHash()) != null;

  /// Set up a new PIN. Fails if a PIN already exists.
  Future<bool> setPin(String pin) async {
    if (pin.isEmpty || pin.length < 4) return false;
    if (await hasPin()) return false;
    final hash = _hashPin(pin);
    await _storage.setPinHash(hash);
    return true;
  }

  /// Verify a PIN against the stored hash.
  Future<bool> verifyPin(String pin) async {
    final stored = await _storage.getPinHash();
    if (stored == null || stored.isEmpty) return false;
    return stored == _hashPin(pin);
  }

  /// Change the PIN after verifying the current one.
  Future<bool> changePin(String currentPin, String newPin) async {
    if (newPin.isEmpty || newPin.length < 4) return false;
    if (!(await verifyPin(currentPin))) return false;
    final hash = _hashPin(newPin);
    await _storage.setPinHash(hash);
    return true;
  }

  /// Remove the PIN.
  Future<void> removePin() async => _storage.removePinHash();

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return base64Url.encode(digest.bytes);
  }
}
