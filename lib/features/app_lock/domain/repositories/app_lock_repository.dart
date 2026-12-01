import 'package:clips_tack/features/app_lock/domain/entities/app_lock_settings.dart';

abstract interface class AppLockRepository {
  Future<AppLockSettings> loadSettings();
  Future<void> setPin(String pin);
  Future<bool> verifyPin(String pin);
  Future<void> clearLock();
  Future<void> setBiometricEnabled(bool value);
  Future<bool> authenticateWithBiometrics(String reason);
}
