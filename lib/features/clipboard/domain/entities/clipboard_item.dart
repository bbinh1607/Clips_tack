import 'package:flutter/foundation.dart';

import 'clip_metadata.dart';

enum ClipKind { text, link, phone }

@immutable
class ClipboardItem {
  const ClipboardItem({
    required this.id,
    required this.content,
    required this.createdAt,
    this.isPinned = false,
    this.isLocked = false,
    this.folder = ClipMetadata.emptyFolder,
    this.tags = const <String>[],
  });

  final String id;
  final String content;
  final DateTime createdAt;
  final bool isPinned;
  final bool isLocked;
  final String folder;
  final List<String> tags;

  ClipKind get kind => _detectKind(content);

  String get preview => content.replaceAll(RegExp(r'\s+'), ' ').trim();

  String get normalizedFolder => ClipMetadata.normalizeFolder(folder);

  bool get hasFolder => normalizedFolder.isNotEmpty;

  List<String> get normalizedTags => ClipMetadata.normalizeTags(tags);

  bool get hasTags => normalizedTags.isNotEmpty;

  bool matchesQuery(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return true;
    }

    return content.toLowerCase().contains(normalizedQuery) ||
        normalizedFolder.toLowerCase().contains(normalizedQuery) ||
        normalizedTags.any(
          (tag) => tag.toLowerCase().contains(normalizedQuery),
        );
  }

  bool matchesFolder(String value) {
    final normalized = ClipMetadata.normalizeFolder(value);
    if (normalized.isEmpty) {
      return true;
    }

    return normalizedFolder.toLowerCase() == normalized.toLowerCase();
  }

  bool matchesTag(String value) {
    final normalized = ClipMetadata.normalizeTags([value]);
    if (normalized.isEmpty) {
      return true;
    }

    final selectedTag = normalized.first.toLowerCase();
    return normalizedTags.any((tag) => tag.toLowerCase() == selectedTag);
  }

  ClipboardItem copyWith({
    String? id,
    String? content,
    DateTime? createdAt,
    bool? isPinned,
    bool? isLocked,
    String? folder,
    List<String>? tags,
  }) {
    return ClipboardItem(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isPinned: isPinned ?? this.isPinned,
      isLocked: isLocked ?? this.isLocked,
      folder: folder ?? this.folder,
      tags: tags ?? this.tags,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ClipboardItem &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            content == other.content &&
            createdAt == other.createdAt &&
            isPinned == other.isPinned &&
            isLocked == other.isLocked &&
            folder == other.folder &&
            listEquals(tags, other.tags);
  }

  @override
  int get hashCode => Object.hash(
    id,
    content,
    createdAt,
    isPinned,
    isLocked,
    folder,
    Object.hashAll(tags),
  );
}

ClipKind _detectKind(String value) {
  final trimmed = value.trim();

  if (RegExp(r'https?://', caseSensitive: false).hasMatch(trimmed)) {
    return ClipKind.link;
  }

  if (RegExp(r'(\+?\d[\d\s().-]{6,}\d)').hasMatch(trimmed)) {
    return ClipKind.phone;
  }

  return ClipKind.text;
}
