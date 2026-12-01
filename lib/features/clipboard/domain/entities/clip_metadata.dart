abstract final class ClipMetadata {
  static const emptyFolder = '';

  static String normalizeFolder(String? value) {
    return value?.trim() ?? emptyFolder;
  }

  static List<String> normalizeTags(Iterable<String> values) {
    final seen = <String>{};
    final tags = <String>[];

    for (final value in values) {
      final normalized = _normalizeTag(value);
      if (normalized.isEmpty) {
        continue;
      }

      final key = normalized.toLowerCase();
      if (seen.add(key)) {
        tags.add(normalized);
      }
    }

    return tags;
  }

  static List<String> parseTags(String value) {
    return normalizeTags(value.split(RegExp(r'[,;\n]')));
  }

  static String _normalizeTag(String value) {
    return value.trim().replaceFirst(RegExp(r'^#+'), '').trim();
  }
}
