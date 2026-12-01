class AppLockState {
  const AppLockState({
    this.isLoading = true,
    this.isEnabled = false,
    this.isLocked = false,
    this.isBiometricEnabled = false,
    this.canUseBiometrics = false,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isEnabled;
  final bool isLocked;
  final bool isBiometricEnabled;
  final bool canUseBiometrics;
  final String? errorMessage;

  bool get canUnlockWithBiometrics =>
      isEnabled && isBiometricEnabled && canUseBiometrics;

  AppLockState copyWith({
    bool? isLoading,
    bool? isEnabled,
    bool? isLocked,
    bool? isBiometricEnabled,
    bool? canUseBiometrics,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return AppLockState(
      isLoading: isLoading ?? this.isLoading,
      isEnabled: isEnabled ?? this.isEnabled,
      isLocked: isLocked ?? this.isLocked,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      canUseBiometrics: canUseBiometrics ?? this.canUseBiometrics,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}
