class AppLockSettings {
  const AppLockSettings({
    required this.isEnabled,
    required this.isBiometricEnabled,
    required this.canUseBiometrics,
  });

  final bool isEnabled;
  final bool isBiometricEnabled;
  final bool canUseBiometrics;
}
