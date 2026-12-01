import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/widgets/app_button.dart';
import 'package:clips_tack/core/widgets/app_text.dart';
import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  late final TextEditingController _pinController;
  String? _errorText;
  bool _isUnlocking = false;
  bool _didAskBiometrics = false;

  @override
  void initState() {
    super.initState();
    _pinController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryBiometricsOnOpen();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _tryBiometricsOnOpen() async {
    final state = context.read<AppLockCubit>().state;
    if (_didAskBiometrics || !state.canUnlockWithBiometrics) {
      return;
    }

    _didAskBiometrics = true;
    await _unlockWithBiometrics();
  }

  Future<void> _unlockWithPin() async {
    final pin = _pinController.text.trim();
    if (pin.isEmpty || _isUnlocking) {
      return;
    }

    setState(() {
      _isUnlocking = true;
      _errorText = null;
    });

    final didUnlock = await context.read<AppLockCubit>().unlockWithPin(pin);

    if (!mounted) {
      return;
    }

    setState(() {
      _isUnlocking = false;
      _errorText = didUnlock ? null : context.l10n.appLockWrongPinMessage;
    });

    if (!didUnlock) {
      _pinController.clear();
    }
  }

  Future<void> _unlockWithBiometrics() async {
    if (_isUnlocking) {
      return;
    }

    setState(() {
      _isUnlocking = true;
      _errorText = null;
    });

    final didUnlock = await context.read<AppLockCubit>().unlockWithBiometrics(
      context.l10n.appLockBiometricReason,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isUnlocking = false;
      _errorText = didUnlock ? null : context.l10n.appLockBiometricFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppLockCubit, AppLockState>(
      listenWhen: (previous, current) =>
          previous.canUnlockWithBiometrics != current.canUnlockWithBiometrics,
      listener: (context, state) {
        if (state.canUnlockWithBiometrics) {
          _tryBiometricsOnOpen();
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppInsets.page,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          context.colors.surface,
                          context.colors.primary,
                          AppOpacity.tintedSurface,
                        ),
                        borderRadius: AppRadius.large,
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        color: context.colors.primary,
                        size: AppSize.iconLarge,
                      ),
                    ),
                    const SizedBox(height: AppSpace.section),
                    AppText.titleLarge(
                      context.l10n.appLockTitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpace.lg),
                    AppText.bodyMedium(
                      context.l10n.appLockSubtitle,
                      textAlign: TextAlign.center,
                      color: Color.lerp(
                        context.colors.onSurface,
                        context.colors.surface,
                        AppOpacity.mutedText,
                      ),
                    ),
                    const SizedBox(height: AppSpace.section),
                    TextField(
                      controller: _pinController,
                      autofocus: true,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration: InputDecoration(
                        labelText: context.l10n.appLockPinLabel,
                        errorText: _errorText,
                        prefixIcon: const Icon(Icons.pin_rounded),
                      ),
                      onSubmitted: (_) => _unlockWithPin(),
                    ),
                    const SizedBox(height: AppSpace.xxl),
                    AppButton.primary(
                      label: context.l10n.appLockUnlockAction,
                      leadingIcon: Icons.lock_open_rounded,
                      onPressed: _isUnlocking ? null : _unlockWithPin,
                    ),
                    BlocBuilder<AppLockCubit, AppLockState>(
                      builder: (context, state) {
                        if (!state.canUnlockWithBiometrics) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpace.lg),
                          child: AppButton.outline(
                            label: context.l10n.appLockBiometricAction,
                            leadingIcon: Icons.fingerprint_rounded,
                            onPressed: _isUnlocking
                                ? null
                                : _unlockWithBiometrics,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
