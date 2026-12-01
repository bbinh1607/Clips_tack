import 'package:clips_tack/app/cubit/app_settings_cubit.dart';
import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/widgets/app_text.dart';
import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:clips_tack/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:clips_tack/features/home/presentation/controllers/overlay_bubble_controller.dart';
import 'package:clips_tack/features/home/presentation/widgets/settings_account_identity_tile.dart';
import 'package:clips_tack/features/home/presentation/widgets/settings_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

typedef _AppLockErrorMessages = ({
  String biometricsUnavailable,
  String generic,
  String invalidPin,
  String wrongPin,
});

bool _isValidPin(String pin) {
  return RegExp(r'^\d{4,8}$').hasMatch(pin);
}

List<TextInputFormatter> get _pinInputFormatters {
  return [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(8),
  ];
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  late final OverlayBubbleController _overlayBubbleController;
  ScaffoldMessengerState? _scaffoldMessenger;

  @override
  void initState() {
    super.initState();
    _overlayBubbleController = OverlayBubbleController();
    WidgetsBinding.instance.addObserver(this);
    _refreshOverlayState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _overlayBubbleController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOverlayState();
    }
  }

  Future<void> _refreshOverlayState() async {
    final feedback = await _overlayBubbleController.refresh();

    if (!mounted) {
      return;
    }

    _showOverlayFeedback(feedback);
  }

  Future<void> _setBubbleEnabled(bool value) async {
    final feedback = await _overlayBubbleController.setBubbleEnabled(
      value,
      confirmPermission: _confirmOverlayPermission,
    );

    if (!mounted) {
      return;
    }

    _showOverlayFeedback(feedback);
  }

  Future<bool> _confirmOverlayPermission() async {
    final l10n = context.l10n;
    final materialL10n = MaterialLocalizations.of(context);

    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: AppText.titleMedium(l10n.overlayBubbleTitle),
              content: AppText.bodyMedium(l10n.overlayPermissionMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(materialL10n.cancelButtonLabel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(materialL10n.okButtonLabel),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  void _showOverlayFeedback(OverlayBubbleFeedback? feedback) {
    if (feedback == null) {
      return;
    }

    switch (feedback) {
      case OverlayBubbleFeedback.started:
        _showSnackBar(context.l10n.overlayStartedMessage);
      case OverlayBubbleFeedback.stopped:
        _showSnackBar(context.l10n.overlayStoppedMessage);
      case OverlayBubbleFeedback.permissionNeeded:
        _showSnackBar(context.l10n.overlayPermissionMessage);
    }
  }

  void _showSnackBar(String message) {
    final messenger = _scaffoldMessenger;
    if (messenger == null) {
      return;
    }

    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: AppText.bodyMedium(message)));
  }

  Future<void> _setAppLockEnabled(bool value) async {
    final cubit = context.read<AppLockCubit>();
    final l10n = context.l10n;
    final errorMessages = _appLockErrorMessages();

    if (value) {
      final pin = await _showCreatePinDialog();
      if (pin == null) {
        return;
      }

      final didEnable = await cubit.enablePin(pin);
      if (!mounted) {
        return;
      }

      _showSnackBar(
        didEnable
            ? l10n.appLockEnabledMessage
            : _appLockErrorMessage(cubit.state.errorMessage, errorMessages),
      );
      return;
    }

    final pin = await _showPinDialog(title: l10n.disableAppLockTitle);
    if (pin == null) {
      return;
    }

    final didDisable = await cubit.disableLock(pin);
    if (!mounted) {
      return;
    }

    _showSnackBar(
      didDisable
          ? l10n.appLockDisabledMessage
          : _appLockErrorMessage(cubit.state.errorMessage, errorMessages),
    );
  }

  Future<void> _setBiometricEnabled(bool value) async {
    final cubit = context.read<AppLockCubit>();
    final l10n = context.l10n;
    final errorMessages = _appLockErrorMessages();
    final didUpdate = await cubit.setBiometricEnabled(
      value: value,
      reason: l10n.appLockBiometricReason,
    );

    if (!mounted) {
      return;
    }

    if (!didUpdate) {
      _showSnackBar(
        _appLockErrorMessage(cubit.state.errorMessage, errorMessages),
      );
      return;
    }

    _showSnackBar(
      value ? l10n.biometricEnabledMessage : l10n.biometricDisabledMessage,
    );
  }

  Future<void> _changePin() async {
    final cubit = context.read<AppLockCubit>();
    final l10n = context.l10n;
    final errorMessages = _appLockErrorMessages();
    final result = await _showChangePinDialog();
    if (result == null) {
      return;
    }

    final didChange = await cubit.changePin(
      currentPin: result.currentPin,
      nextPin: result.nextPin,
    );

    if (!mounted) {
      return;
    }

    _showSnackBar(
      didChange
          ? l10n.pinChangedMessage
          : _appLockErrorMessage(cubit.state.errorMessage, errorMessages),
    );
  }

  _AppLockErrorMessages _appLockErrorMessages() {
    final l10n = context.l10n;

    return (
      biometricsUnavailable: l10n.biometricUnavailableSubtitle,
      generic: l10n.appLockGenericError,
      invalidPin: l10n.appLockInvalidPinMessage,
      wrongPin: l10n.appLockWrongPinMessage,
    );
  }

  String _appLockErrorMessage(String? error, _AppLockErrorMessages messages) {
    return switch (error) {
      'wrong_pin' => messages.wrongPin,
      'invalid_pin' => messages.invalidPin,
      'biometrics_unavailable' => messages.biometricsUnavailable,
      _ => messages.generic,
    };
  }

  Future<String?> _showPinDialog({required String title}) {
    final l10n = context.l10n;
    final materialL10n = MaterialLocalizations.of(context);

    return showDialog<String>(
      context: context,
      builder: (_) => _PinDialog(
        title: title,
        pinLabel: l10n.appLockPinLabel,
        cancelLabel: materialL10n.cancelButtonLabel,
        okLabel: materialL10n.okButtonLabel,
      ),
    );
  }

  Future<String?> _showCreatePinDialog() {
    final l10n = context.l10n;
    final materialL10n = MaterialLocalizations.of(context);

    return showDialog<String>(
      context: context,
      builder: (_) => _CreatePinDialog(
        title: l10n.createAppLockPinTitle,
        pinLabel: l10n.appLockPinLabel,
        confirmPinLabel: l10n.appLockConfirmPinLabel,
        invalidPinMessage: l10n.appLockInvalidPinMessage,
        mismatchMessage: l10n.appLockPinMismatchMessage,
        cancelLabel: materialL10n.cancelButtonLabel,
        createLabel: l10n.createPinAction,
      ),
    );
  }

  Future<({String currentPin, String nextPin})?> _showChangePinDialog() {
    final l10n = context.l10n;
    final materialL10n = MaterialLocalizations.of(context);

    return showDialog<({String currentPin, String nextPin})>(
      context: context,
      builder: (_) => _ChangePinDialog(
        title: l10n.changePinAction,
        currentPinLabel: l10n.currentPinLabel,
        nextPinLabel: l10n.newPinLabel,
        confirmPinLabel: l10n.appLockConfirmPinLabel,
        invalidPinMessage: l10n.appLockInvalidPinMessage,
        mismatchMessage: l10n.appLockPinMismatchMessage,
        cancelLabel: materialL10n.cancelButtonLabel,
        updateLabel: l10n.updateClipButton,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _overlayBubbleController,
      builder: (context, child) {
        final settingsState = context.watch<AppSettingsCubit>().state;
        final clipboardState = context.watch<ClipboardBloc>().state;
        final authState = context.watch<AuthBloc>().state;
        final appLockState = context.watch<AppLockCubit>().state;
        final authUser = authState.maybeWhen(
          authenticated: (user) => user,
          orElse: () => null,
        );
        final isAuthLoading = authState.maybeWhen(
          loading: () => true,
          orElse: () => false,
        );
        final l10n = context.l10n;

        return ListView(
          padding: AppInsets.pageWithBottomNav,
          children: [
            SettingsAccountIdentityTile(user: authUser),
            const SizedBox(height: AppSpace.screen),
            AppText.bodyLarge(l10n.settingsIntro),
            const SizedBox(height: AppSpace.screen),
            SettingsAppearanceSection(
              themeMode: settingsState.themeMode,
              onToggleTheme: context.read<AppSettingsCubit>().toggleTheme,
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsLanguageSection(
              locale: settingsState.locale,
              onLocaleSelected: context.read<AppSettingsCubit>().setLocale,
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsSecuritySection(
              state: appLockState,
              onLockChanged: _setAppLockEnabled,
              onBiometricChanged: _setBiometricEnabled,
              onChangePin: _changePin,
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsOverlayBubbleSection(
              state: _overlayBubbleController.state,
              onChanged: _setBubbleEnabled,
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsClipboardSection(
              totalCount: clipboardState.items.length,
              pinnedCount: clipboardState.pinnedCount,
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsAccountSection(
              isLoading: isAuthLoading,
              onLogout: () =>
                  context.read<AuthBloc>().add(const AuthEvent.logout()),
            ),
          ],
        );
      },
    );
  }
}

class _PinDialog extends StatefulWidget {
  const _PinDialog({
    required this.cancelLabel,
    required this.okLabel,
    required this.pinLabel,
    required this.title,
  });

  final String cancelLabel;
  final String okLabel;
  final String pinLabel;
  final String title;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText.titleMedium(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        inputFormatters: _pinInputFormatters,
        decoration: InputDecoration(labelText: widget.pinLabel),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.okLabel)),
      ],
    );
  }
}

class _CreatePinDialog extends StatefulWidget {
  const _CreatePinDialog({
    required this.cancelLabel,
    required this.confirmPinLabel,
    required this.createLabel,
    required this.invalidPinMessage,
    required this.mismatchMessage,
    required this.pinLabel,
    required this.title,
  });

  final String cancelLabel;
  final String confirmPinLabel;
  final String createLabel;
  final String invalidPinMessage;
  final String mismatchMessage;
  final String pinLabel;
  final String title;

  @override
  State<_CreatePinDialog> createState() => _CreatePinDialogState();
}

class _CreatePinDialogState extends State<_CreatePinDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final pin = _pinController.text.trim();
    final confirmPin = _confirmController.text.trim();

    if (!_isValidPin(pin)) {
      setState(() => _errorText = widget.invalidPinMessage);
      return;
    }

    if (pin != confirmPin) {
      setState(() => _errorText = widget.mismatchMessage);
      return;
    }

    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText.titleMedium(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pinController,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: _pinInputFormatters,
            decoration: InputDecoration(
              labelText: widget.pinLabel,
              errorText: _errorText,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _confirmController,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: _pinInputFormatters,
            decoration: InputDecoration(labelText: widget.confirmPinLabel),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.createLabel)),
      ],
    );
  }
}

class _ChangePinDialog extends StatefulWidget {
  const _ChangePinDialog({
    required this.cancelLabel,
    required this.confirmPinLabel,
    required this.currentPinLabel,
    required this.invalidPinMessage,
    required this.mismatchMessage,
    required this.nextPinLabel,
    required this.title,
    required this.updateLabel,
  });

  final String cancelLabel;
  final String confirmPinLabel;
  final String currentPinLabel;
  final String invalidPinMessage;
  final String mismatchMessage;
  final String nextPinLabel;
  final String title;
  final String updateLabel;

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  final _currentController = TextEditingController();
  final _nextController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _nextController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final currentPin = _currentController.text.trim();
    final nextPin = _nextController.text.trim();
    final confirmPin = _confirmController.text.trim();

    if (!_isValidPin(currentPin) || !_isValidPin(nextPin)) {
      setState(() => _errorText = widget.invalidPinMessage);
      return;
    }

    if (nextPin != confirmPin) {
      setState(() => _errorText = widget.mismatchMessage);
      return;
    }

    Navigator.of(context).pop((currentPin: currentPin, nextPin: nextPin));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText.titleMedium(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _currentController,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: _pinInputFormatters,
            decoration: InputDecoration(
              labelText: widget.currentPinLabel,
              errorText: _errorText,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _nextController,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: _pinInputFormatters,
            decoration: InputDecoration(labelText: widget.nextPinLabel),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _confirmController,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: _pinInputFormatters,
            decoration: InputDecoration(labelText: widget.confirmPinLabel),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.updateLabel)),
      ],
    );
  }
}
