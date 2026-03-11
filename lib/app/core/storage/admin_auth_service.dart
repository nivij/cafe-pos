import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';

import '../../shared/models/admin_credentials.dart';

/// Handles admin PIN storage and verification.
/// The PIN is never stored in plain text — only its SHA-256 hash.
class AdminAuthService {

  static const _boxKey = 'admin_pin';

  /// Hash a plain PIN string using SHA-256.
  static String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  /// Returns true if an admin PIN has been set up.
  static bool hasPinSetup() {
    final box = Hive.box<AdminCredentials>('admin');
    return box.get(_boxKey) != null;
  }

  /// Set or update the admin PIN.
  /// Call this on first run (setup) or from the change-PIN screen.
  static Future<void> setPin(String newPin) async {
    final box = Hive.box<AdminCredentials>('admin');
    final creds = AdminCredentials(pinHash: _hashPin(newPin));
    await box.put(_boxKey, creds);
  }

  /// Returns true if the provided PIN matches the stored hash.
  static bool verifyPin(String pin) {
    final box = Hive.box<AdminCredentials>('admin');
    final creds = box.get(_boxKey);
    if (creds == null) return false;
    return creds.pinHash == _hashPin(pin);
  }
}
