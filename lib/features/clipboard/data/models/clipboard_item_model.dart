import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clip_metadata.dart';

class ClipboardItemModel extends ClipboardItem {
  const ClipboardItemModel({
    required super.id,
    required super.content,
    required super.createdAt,
    super.isPinned,
    super.isLocked,
    super.folder,
    super.tags,
  });

  factory ClipboardItemModel.fromEntity(ClipboardItem item) {
    return ClipboardItemModel(
      id: item.id,
      content: item.content,
      createdAt: item.createdAt,
      isPinned: item.isPinned,
      isLocked: item.isLocked,
      folder: item.normalizedFolder,
      tags: item.normalizedTags,
    );
  }

  factory ClipboardItemModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];

    return ClipboardItemModel(
      id: json['id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isPinned: json['isPinned'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? false,
      folder: ClipMetadata.normalizeFolder(json['folder'] as String?),
      tags: rawTags is List
          ? ClipMetadata.normalizeTags(rawTags.whereType<String>())
          : const <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'isPinned': isPinned,
      'isLocked': isLocked,
      'folder': normalizedFolder,
      'tags': normalizedTags,
    };
  }

  ClipboardItem toEntity() {
    return ClipboardItem(
      id: id,
      content: content,
      createdAt: createdAt,
      isPinned: isPinned,
      isLocked: isLocked,
      folder: normalizedFolder,
      tags: normalizedTags,
    );
  }
}
