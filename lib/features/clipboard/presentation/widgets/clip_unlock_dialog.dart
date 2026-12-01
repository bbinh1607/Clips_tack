import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/widgets/app_text.dart';
import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<bool> showClipUnlockDialog({required BuildContext context}) async {
  final didUnlock = await showDialog<bool>(
    context: context,
    builder: (_) => const ClipUnlockDialog(),
  );

  return didUnlock ?? false;
}

class ClipUnlockDialog extends StatefulWidget {
  const ClipUnlockDialog({super.key});

  @override
  State<ClipUnlockDialog> createState() => _ClipUnlockDialogState();
}

class _ClipUnlockDialogState extends State<ClipUnlockDialog> {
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

    final didUnlock = await context.read<AppLockCubit>().verifyPinForAccess(
      pin,
    );

    if (!mounted) {
      return;
    }

    if (didUnlock) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isUnlocking = false;
      _errorText = context.l10n.appLockWrongPinMessage;
    });
    _pinController.clear();
  }

  Future<void> _unlockWithBiometrics() async {
    if (_isUnlocking) {
      return;
    }

    setState(() {
      _isUnlocking = true;
      _errorText = null;
    });

    final didUnlock = await context
        .read<AppLockCubit>()
        .authenticateBiometricsForAccess(context.l10n.clipUnlockBiometricReason);

    if (!mounted) {
      return;
    }

    if (didUnlock) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isUnlocking = false;
      _errorText = context.l10n.appLockBiometricFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appLockState = context.watch<AppLockCubit>().state;
    final materialL10n = MaterialLocalizations.of(context);

    return AlertDialog(
      title: AppText.titleMedium(l10n.lockedClipTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText.bodyMedium(l10n.lockedClipHiddenMessage),
          const SizedBox(height: AppSpace.xxl),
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
              labelText: l10n.appLockPinLabel,
              errorText: _errorText,
              prefixIcon: const Icon(Icons.pin_rounded),
            ),
            onSubmitted: (_) => _unlockWithPin(),
          ),
          if (appLockState.canUnlockWithBiometrics) ...[
            const SizedBox(height: AppSpace.lg),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.fingerprint_rounded),
                label: Text(l10n.appLockBiometricAction),
                onPressed: _isUnlocking ? null : _unlockWithBiometrics,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isUnlocking ? null : () => Navigator.of(context).pop(),
          child: Text(materialL10n.cancelButtonLabel),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.lock_open_rounded),
          label: Text(l10n.appLockUnlockAction),
          onPressed: _isUnlocking ? null : _unlockWithPin,
        ),
      ],
    );
  }
}
