import 'dart:async';

import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/platform/mobile_shortcut_channel.dart';
import 'package:clips_tack/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

class ClipboardCapture extends StatefulWidget {
  const ClipboardCapture({required this.child, super.key});

  final Widget child;

  @override
  State<ClipboardCapture> createState() => _ClipboardCaptureState();
}

class _ClipboardCaptureState extends State<ClipboardCapture>
    with WidgetsBindingObserver {
  late final ClipboardBloc _bloc;
  StreamSubscription<void>? _shareSubscription;
  Future<void> _shareWork = Future.value();

  bool get _supportsSharing =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<ClipboardBloc>();
    WidgetsBinding.instance.addObserver(this);
    _updateTracking(context.read<AuthBloc>().state);
    if (_supportsSharing) {
      MobileShortcutChannel.initialize();
      _shareSubscription = MobileShortcutChannel.sharedTextNotifications.listen(
        (_) => _queueSharedTextImport(),
      );
      _queueSharedTextImport();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _updateTracking(context.read<AuthBloc>().state);
    if (state == AppLifecycleState.resumed && _supportsSharing) {
      _queueSharedTextImport();
    }
  }

  void _updateTracking(AuthState authState) {
    _bloc.setForeground(
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          authState.maybeWhen(authenticated: (_) => true, orElse: () => false),
    );
  }

  void _queueSharedTextImport() {
    _shareWork = _shareWork.then((_) => _importSharedText());
  }

  Future<void> _importSharedText() async {
    try {
      while (mounted) {
        final text = await MobileShortcutChannel.peekSharedText();
        if (!mounted || text == null) return;
        final l10n = context.l10n;
        final bool added;
        try {
          added = await _bloc.addClip(text);
        } catch (_) {
          await MobileShortcutChannel.finishSharedText(
            saved: false,
            message: l10n.clipSaveFailedMessage,
          );
          return;
        }
        await MobileShortcutChannel.finishSharedText(
          saved: true,
          message: added ? l10n.savedMessage : l10n.duplicateClipMessage,
        );
      }
    } on PlatformException {
      // Pending shares can be read again on the next resume.
    } on MissingPluginException {
      // No Android activity is attached to this Flutter engine.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shareSubscription?.cancel();
    _bloc.setForeground(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listener: (_, authState) => _updateTracking(authState),
    child: widget.child,
  );
}
