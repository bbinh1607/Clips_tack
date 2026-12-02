part of 'clipboard_bloc.dart';

sealed class ClipboardEvent {
  const ClipboardEvent();
}

final class ClipboardStarted extends ClipboardEvent {
  const ClipboardStarted();
}

final class ClipboardSearchChanged extends ClipboardEvent {
  const ClipboardSearchChanged(this.query);

  final String query;
}

final class ClipboardFolderFilterChanged extends ClipboardEvent {
  const ClipboardFolderFilterChanged(this.folder);

  final String folder;
}

final class ClipboardTagFilterChanged extends ClipboardEvent {
  const ClipboardTagFilterChanged(this.tag);

  final String tag;
}

final class ClipboardMetadataFiltersCleared extends ClipboardEvent {
  const ClipboardMetadataFiltersCleared();
}

final class ClipboardDraftRequested extends ClipboardEvent {
  const ClipboardDraftRequested(this.completer);

  final Completer<String?> completer;
}

final class ClipboardClipCopied extends ClipboardEvent {
  const ClipboardClipCopied({required this.item, required this.completer});

  final ClipboardItem item;
  final Completer<void> completer;
}

final class ClipboardClipAdded extends ClipboardEvent {
  const ClipboardClipAdded({
    required this.content,
    required this.completer,
    this.folder,
    this.tags = const <String>[],
  });

  final String content;
  final Completer<bool> completer;
  final String? folder;
  final List<String> tags;
}

final class ClipboardClipUpdated extends ClipboardEvent {
  const ClipboardClipUpdated({
    required this.id,
    required this.content,
    required this.completer,
    this.folder,
    this.tags,
  });

  final String id;
  final String content;
  final Completer<bool> completer;
  final String? folder;
  final List<String>? tags;
}

final class ClipboardClipPinToggled extends ClipboardEvent {
  const ClipboardClipPinToggled(this.id, this.completer);

  final String id;
  final Completer<bool> completer;
}

final class ClipboardClipLockToggled extends ClipboardEvent {
  const ClipboardClipLockToggled(this.id, this.completer);

  final String id;
  final Completer<bool> completer;
}

final class ClipboardClipUnlockedForSession extends ClipboardEvent {
  const ClipboardClipUnlockedForSession(this.id);

  final String id;
}

final class ClipboardClipDeleted extends ClipboardEvent {
  const ClipboardClipDeleted(this.id, this.completer);

  final String id;
  final Completer<ClipboardItem?> completer;
}

final class ClipboardClipRestored extends ClipboardEvent {
  const ClipboardClipRestored(this.item, this.completer);

  final ClipboardItem item;
  final Completer<bool> completer;
}
