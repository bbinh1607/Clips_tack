import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'clipboard_state.freezed.dart';

@freezed
abstract class ClipboardState with _$ClipboardState {
  const ClipboardState._();

  const factory ClipboardState({
    @Default(<ClipboardItem>[]) List<ClipboardItem> items,
    @Default('') String searchQuery,
    @Default('') String selectedFolder,
    @Default('') String selectedTag,
    @Default(<String>{}) Set<String> unlockedClipIds,
  }) = _ClipboardState;

  List<ClipboardItem> get pinnedItems =>
      items.where((item) => item.isPinned).toList(growable: false);

  int get pinnedCount => pinnedItems.length;

  bool get hasSearchQuery => searchQuery.trim().isNotEmpty;

  String get activeFolder => selectedFolder.trim();

  String get activeTag => selectedTag.trim();

  bool get hasFolderFilter => activeFolder.isNotEmpty;

  bool get hasTagFilter => activeTag.isNotEmpty;

  bool get hasMetadataFilter => hasFolderFilter || hasTagFilter;

  bool get hasActiveFilters => hasSearchQuery || hasMetadataFilter;

  bool isClipUnlocked(ClipboardItem item) {
    return !item.isLocked || unlockedClipIds.contains(item.id);
  }

  List<String> get folders {
    final seen = <String>{};
    final result = <String>[];

    for (final item in items) {
      final folder = item.normalizedFolder;
      if (folder.isEmpty) {
        continue;
      }

      final key = folder.toLowerCase();
      if (seen.add(key)) {
        result.add(folder);
      }
    }

    result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  List<String> get tags {
    final seen = <String>{};
    final result = <String>[];

    for (final item in items) {
      for (final tag in item.normalizedTags) {
        final key = tag.toLowerCase();
        if (seen.add(key)) {
          result.add(tag);
        }
      }
    }

    result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  List<ClipboardItem> visibleItems({required bool pinnedOnly}) {
    final source = scopedItems(pinnedOnly: pinnedOnly);
    if (!hasSearchQuery) {
      return source;
    }

    return source
        .where((item) => isClipUnlocked(item) && item.matchesQuery(searchQuery))
        .toList(growable: false);
  }

  List<ClipboardItem> scopedItems({required bool pinnedOnly}) {
    final source = pinnedOnly ? pinnedItems : items;
    if (!hasMetadataFilter) {
      return source;
    }

    return source
        .where(
          (item) =>
              item.matchesFolder(activeFolder) && item.matchesTag(activeTag),
        )
        .toList(growable: false);
  }
}
