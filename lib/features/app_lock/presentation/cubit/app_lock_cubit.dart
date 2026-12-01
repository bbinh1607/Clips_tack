import 'package:bloc/bloc.dart';
import 'package:clips_tack/features/app_lock/domain/repositories/app_lock_repository.dart';

import 'app_lock_state.dart';

class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit(this._repository) : super(const AppLockState());

  final AppLockRepository _repository;

  Future<void> load() async {
    final settings = await _repository.loadSettings();

    emit(
      state.copyWith(
        isLoading: false,
        isEnabled: settings.isEnabled,
        isBiometricEnabled: settings.isBiometricEnabled,
        canUseBiometrics: settings.canUseBiometrics,
        isLocked: settings.isEnabled,
        clearErrorMessage: true,
      ),
    );
  }

  void lockIfEnabled() {
    if (!state.isEnabled || state.isLocked) {
      return;
    }

    emit(state.copyWith(isLocked: true, clearErrorMessage: true));
  }

  void unlockSession() {
    emit(state.copyWith(isLocked: false, clearErrorMessage: true));
  }

  Future<bool> enablePin(String pin) async {
    final normalized = pin.trim();
    if (!_isValidPin(normalized)) {
      emit(state.copyWith(errorMessage: 'invalid_pin'));
      return false;
    }

    await _repository.setPin(normalized);
    final settings = await _repository.loadSettings();

    emit(
      state.copyWith(
        isLoading: false,
        isEnabled: true,
        isLocked: false,
        isBiometricEnabled: settings.isBiometricEnabled,
        canUseBiometrics: settings.canUseBiometrics,
        clearErrorMessage: true,
      ),
    );

    return true;
  }

  Future<bool> disableLock(String pin) async {
    final verified = await _repository.verifyPin(pin.trim());
    if (!verified) {
      emit(state.copyWith(errorMessage: 'wrong_pin'));
      return false;
    }

    await _repository.clearLock();

    emit(
      state.copyWith(
        isEnabled: false,
        isLocked: false,
        isBiometricEnabled: false,
        clearErrorMessage: true,
      ),
    );

    return true;
  }

  Future<bool> changePin({
    required String currentPin,
    required String nextPin,
  }) async {
    final verified = await _repository.verifyPin(currentPin.trim());
    if (!verified) {
      emit(state.copyWith(errorMessage: 'wrong_pin'));
      return false;
    }

    final normalizedNext = nextPin.trim();
    if (!_isValidPin(normalizedNext)) {
      emit(state.copyWith(errorMessage: 'invalid_pin'));
      return false;
    }

    await _repository.setPin(normalizedNext);
    emit(state.copyWith(clearErrorMessage: true));

    return true;
  }

  Future<bool> unlockWithPin(String pin) async {
    final verified = await _repository.verifyPin(pin.trim());
    if (!verified) {
      emit(state.copyWith(errorMessage: 'wrong_pin'));
      return false;
    }

    emit(state.copyWith(isLocked: false, clearErrorMessage: true));
    return true;
  }

  Future<bool> unlockWithBiometrics(String reason) async {
    if (!state.canUnlockWithBiometrics) {
      return false;
    }

    final didUnlock = await _repository.authenticateWithBiometrics(reason);
    if (didUnlock) {
      emit(state.copyWith(isLocked: false, clearErrorMessage: true));
    }

    return didUnlock;
  }

  Future<bool> verifyPinForAccess(String pin) async {
    final verified = await _repository.verifyPin(pin.trim());
    if (!verified) {
      emit(state.copyWith(errorMessage: 'wrong_pin'));
      return false;
    }

    emit(state.copyWith(clearErrorMessage: true));
    return true;
  }

  Future<bool> authenticateBiometricsForAccess(String reason) async {
    if (!state.canUnlockWithBiometrics) {
      return false;
    }

    final didAuthenticate = await _repository.authenticateWithBiometrics(
      reason,
    );
    if (didAuthenticate) {
      emit(state.copyWith(clearErrorMessage: true));
    }

    return didAuthenticate;
  }

  Future<bool> setBiometricEnabled({
    required bool value,
    required String reason,
  }) async {
    if (value && !state.canUseBiometrics) {
      emit(state.copyWith(errorMessage: 'biometrics_unavailable'));
      return false;
    }

    if (value) {
      final didAuthenticate = await _repository.authenticateWithBiometrics(
        reason,
      );
      if (!didAuthenticate) {
        return false;
      }
    }

    await _repository.setBiometricEnabled(value);
    final settings = await _repository.loadSettings();

    emit(
      state.copyWith(
        isBiometricEnabled: settings.isBiometricEnabled,
        canUseBiometrics: settings.canUseBiometrics,
        clearErrorMessage: true,
      ),
    );

    return true;
  }

  bool _isValidPin(String value) {
    return RegExp(r'^\d{4,8}$').hasMatch(value);
  }
}
