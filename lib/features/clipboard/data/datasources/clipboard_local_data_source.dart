import 'dart:convert';

import 'package:clips_tack/core/platform/mobile_shortcut_channel.dart';
import 'package:clips_tack/features/clipboard/data/models/clipboard_item_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ClipboardLocalDataSource {
  Future<List<ClipboardItemModel>> loadItems();
  Future<void> saveItems(List<ClipboardItemModel> items);
}

@LazySingleton(as: ClipboardLocalDataSource)
class ClipboardLocalDataSourceImpl implements ClipboardLocalDataSource {
  static const _key = 'clips';

  @override
  Future<List<ClipboardItemModel>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString == null) {
      return <ClipboardItemModel>[];
    }

    final decoded = jsonDecode(jsonString);
    if (decoded is! List) {
      throw const FormatException('Clipboard history must be a list');
    }
    return decoded
        .cast<Map<String, dynamic>>()
        .map(ClipboardItemModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> saveItems(List<ClipboardItemModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(items.map((item) => item.toJson()).toList());

    if (!await prefs.setString(_key, jsonString)) {
      throw StateError('Could not write clipboard history');
    }
    try {
      await MobileShortcutChannel.updateWidgets();
    } catch (_) {}
  }
}
