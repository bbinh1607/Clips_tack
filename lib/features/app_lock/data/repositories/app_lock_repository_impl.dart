import 'dart:convert';
import 'dart:math';

import 'package:clips_tack/features/app_lock/domain/entities/app_lock_settings.dart';
import 'package:clips_tack/features/app_lock/domain/repositories/app_lock_repository.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLockRepositoryImpl implements AppLockRepository {
  AppLockRepositoryImpl({
    FlutterSecureStorage? secureStorage,
    LocalAuthentication? localAuthentication,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _localAuthentication = localAuthentication ?? LocalAuthentication();

  static const _pinHashKey = 'app_lock_pin_hash';
  static const _pinSaltKey = 'app_lock_pin_salt';
  static const _biometricEnabledKey = 'app_lock_biometric_enabled';

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuthentication;

  @override
  Future<AppLockSettings> loadSettings() async {
    final pinHash = await _secureStorage.read(key: _pinHashKey);
    final biometricsEnabled =
        await _secureStorage.read(key: _biometricEnabledKey) == 'true';
    final canUseBiometrics = await _canUseBiometrics();

    return AppLockSettings(
      isEnabled: pinHash != null,
      isBiometricEnabled:
          pinHash != null && biometricsEnabled && canUseBiometrics,
      canUseBiometrics: canUseBiometrics,
    );
  }

  @override
  Future<void> setPin(String pin) async {
    final salt = _createSalt();
    final hash = _hashPin(pin, salt);

    await _secureStorage.write(key: _pinSaltKey, value: salt);
    await _secureStorage.write(key: _pinHashKey, value: hash);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final salt = await _secureStorage.read(key: _pinSaltKey);
    final hash = await _secureStorage.read(key: _pinHashKey);

    if (salt == null || hash == null) {
      return false;
    }

    return _hashPin(pin, salt) == hash;
  }

  @override
  Future<void> clearLock() async {
    await _secureStorage.delete(key: _pinSaltKey);
    await _secureStorage.delete(key: _pinHashKey);
    await _secureStorage.delete(key: _biometricEnabledKey);
  }

  @override
  Future<void> setBiometricEnabled(bool value) {
    return _secureStorage.write(
      key: _biometricEnabledKey,
      value: value.toString(),
    );
  }

  @override
  Future<bool> authenticateWithBiometrics(String reason) async {
    try {
      return await _localAuthentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> _canUseBiometrics() async {
    try {
      final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;
      final available = await _localAuthentication.getAvailableBiometrics();

      return canCheckBiometrics && available.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  String _createSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }
}
