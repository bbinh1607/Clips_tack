import 'package:clips_tack/app/router/app_router.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/widgets/app_text.dart';
import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:clips_tack/features/clipboard/presentation/models/clip_detail_payload.dart';
import 'package:clips_tack/features/clipboard/presentation/models/clip_editor_payload.dart';
import 'package:clips_tack/features/clipboard/presentation/widgets/clip_unlock_dialog.dart';
import 'package:clips_tack/features/clipboard/presentation/widgets/clipboard_action_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ClipboardActions {
  ClipboardActions(this.context);

  final BuildContext context;

  ClipboardBloc get _bloc => context.read<ClipboardBloc>();

  Future<void> copy(ClipboardItem item) async {
    if (!await unlockForViewing(item) || !context.mounted) return;
    try {
      await _bloc.copyClip(item);
      _showMessage(() => context.l10n.copiedMessage);
    } catch (_) {
      _showMessage(() => context.l10n.clipActionFailedMessage);
    }
  }

  Future<void> togglePin(ClipboardItem item) async {
    final bloc = _bloc;
    try {
      if (!await bloc.togglePin(item.id)) return;
      final pinned = bloc.state.itemById(item.id)?.isPinned;
      if (pinned == null) return;
      _showMessage(
        () =>
            pinned ? context.l10n.pinnedMessage : context.l10n.unpinnedMessage,
      );
    } catch (_) {
      _showMessage(() => context.l10n.clipActionFailedMessage);
    }
  }

  Future<void> toggleLock(ClipboardItem item) async {
    final bloc = _bloc;
    final current = bloc.state.itemById(item.id);
    if (current == null) return;
    if (!current.isLocked && !context.read<AppLockCubit>().state.isEnabled) {
      _showMessage(() => context.l10n.clipLockRequiresAppLockMessage);
      return;
    }

    if (!await unlockForViewing(item) || !context.mounted) return;
    try {
      if (!await bloc.toggleLock(item.id)) return;
      final locked = bloc.state.itemById(item.id)?.isLocked;
      if (locked == null) return;
      _showMessage(
        () => locked
            ? context.l10n.clipLockedMessage
            : context.l10n.clipUnlockedMessage,
      );
    } catch (_) {
      _showMessage(() => context.l10n.clipActionFailedMessage);
    }
  }

  Future<bool> unlockForViewing(ClipboardItem item) async {
    final bloc = _bloc;
    final current = bloc.state.itemById(item.id);
    if (current == null) return false;
    if (bloc.state.isClipUnlocked(current)) return true;

    if (!context.read<AppLockCubit>().state.isEnabled) {
      _showMessage(() => context.l10n.clipLockRequiresAppLockMessage);
      return false;
    }

    final didUnlock = await showClipUnlockDialog(context: context);
    if (!context.mounted || bloc.isClosed || !didUnlock) return false;

    bloc.unlockClipForSession(current.id);
    return true;
  }

  Future<void> open(
    ClipboardItem item,
    Rect? sourceRect, {
    required List<ClipboardItem> Function(ClipboardState state) items,
  }) async {
    if (!await unlockForViewing(item) || !context.mounted) return;
    final state = _bloc.state;
    final current = state.itemById(item.id);
    if (current == null) return;

    final message = await context.pushNamed<String>(
      AppRoutes.clipDetail,
      extra: ClipDetailPayload(
        item: current,
        sourceRect: sourceRect,
        items: items(state),
      ),
    );
    if (message != null) _showMessage(() => message);
  }

  Future<void> edit(ClipboardItem item) async {
    if (!await unlockForViewing(item) || !context.mounted) return;
    final current = _bloc.state.itemById(item.id);
    if (current == null) return;

    final message = await context.pushNamed<String>(
      AppRoutes.editor,
      extra: ClipEditorPayload(
        clipId: current.id,
        initialContent: current.content,
        initialFolder: current.normalizedFolder,
        initialTags: current.normalizedTags,
      ),
    );
    if (message != null) _showMessage(() => message);
  }

  Future<bool> delete(ClipboardItem item) async {
    final bloc = _bloc;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final deleted = await bloc.deleteClip(item.id);
      if (deleted == null) return false;
      _showSnackBar(
        messenger,
        l10n.deletedMessage,
        action: SnackBarAction(
          label: l10n.undoAction,
          onPressed: () async {
            if (bloc.isClosed) return;
            try {
              final restored = await bloc.restoreClip(deleted);
              _showSnackBar(
                messenger,
                restored ? l10n.clipRestoredMessage : l10n.clipRestoreConflict,
              );
            } catch (_) {
              _showSnackBar(messenger, l10n.clipRestoreFailedMessage);
            }
          },
        ),
      );
      return true;
    } catch (_) {
      _showSnackBar(messenger, l10n.clipActionFailedMessage);
      return false;
    }
  }

  Future<void> showMenu(ClipboardItem item) async {
    final current = _bloc.state.itemById(item.id);
    if (current == null) return;
    final action = await showClipboardItemActions(
      context: context,
      item: current,
    );
    if (!context.mounted || action == null) return;

    switch (action) {
      case ClipboardItemAction.copy:
        await copy(current);
      case ClipboardItemAction.pin:
        await togglePin(current);
      case ClipboardItemAction.lock:
        await toggleLock(current);
      case ClipboardItemAction.delete:
        await delete(current);
      case ClipboardItemAction.edit:
        await edit(current);
    }
  }

  void _showMessage(String Function() message) {
    if (!context.mounted) return;
    _showSnackBar(ScaffoldMessenger.of(context), message());
  }

  void _showSnackBar(
    ScaffoldMessengerState messenger,
    String message, {
    SnackBarAction? action,
  }) {
    if (!messenger.mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: AppText.bodyMedium(message), action: action),
      );
  }
}
