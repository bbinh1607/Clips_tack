import 'dart:async';

import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/repositories/clipboard_repository.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/add_clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/clipboard_usecases.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/delete_clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/load_clipboard_items.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/read_clipboard_text.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/save_clipboard_items.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/toggle_clipboard_lock.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/sort_clipboard_items.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/toggle_clipboard_pin.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/update_clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/write_clipboard_text.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads existing history before persisting queued saves', () async {
    final history = Completer<List<ClipboardItem>>();
    final repository = _FakeClipboardRepository()..pendingLoad = history.future;
    final bloc = ClipboardBloc(
      useCases: _buildUseCases(repository),
      enableClipboardTracking: false,
    );
    addTearDown(bloc.close);

    final first = bloc.addClip('First new clip');
    final second = bloc.addClip('Second new clip');
    history.complete([
      ClipboardItem(
        id: 'existing',
        content: 'Existing clip',
        createdAt: DateTime(2024),
      ),
    ]);

    expect(await Future.wait([first, second]), [true, true]);
    expect(repository.savedItems.map((item) => item.content), [
      'Second new clip',
      'First new clip',
      'Existing clip',
    ]);
  });

  test('a failed write leaves the clipboard text eligible for retry', () async {
    final repository = _FakeClipboardRepository()
      ..clipboardText = 'Current clipboard'
      ..rejectWrites = true;
    final bloc = ClipboardBloc(
      useCases: _buildUseCases(repository),
      enableClipboardTracking: false,
    );
    addTearDown(bloc.close);

    await expectLater(bloc.saveCurrentClipboard(), throwsStateError);
    expect(bloc.state.items, isEmpty);
    repository.rejectWrites = false;
    expect(await bloc.saveCurrentClipboard(), isTrue);
    expect(await bloc.saveCurrentClipboard(), isFalse);
    expect(repository.savedItems.single.content, 'Current clipboard');
    repository.clipboardText = ' ';
    expect(await bloc.saveCurrentClipboard(), isNull);
  });

  test(
    'only reads automatically in the foreground and reads on return',
    () async {
      final repository = _FakeClipboardRepository()..clipboardText = 'First';
      final bloc = ClipboardBloc(
        useCases: _buildUseCases(repository),
        pollInterval: const Duration(hours: 1),
      );
      addTearDown(bloc.close);

      bloc.setForeground(true);
      await pumpEventQueue();
      expect(repository.savedItems.single.content, 'First');
      bloc.setForeground(false);
      repository.clipboardText = 'Copied in another app';
      await pumpEventQueue();
      expect(repository.savedItems.single.content, 'First');
      bloc.setForeground(true);
      await pumpEventQueue();
      expect(repository.savedItems.first.content, 'Copied in another app');
      expect(repository.savedItems, hasLength(2));
    },
  );

  test('marks pinned clips without moving them above newer history', () async {
    final bloc = ClipboardBloc(
      useCases: _buildUseCases(_FakeClipboardRepository()),
      enableClipboardTracking: false,
    );
    addTearDown(bloc.close);

    expect(await bloc.addClip('Call +1 202 555 0199'), isTrue);
    expect(await bloc.addClip('https://openai.com'), isTrue);
    expect(await bloc.addClip('https://openai.com'), isFalse);

    final phoneId = bloc.state.items
        .firstWhere((item) => item.content.contains('+1 202 555 0199'))
        .id;

    expect(await bloc.togglePin(phoneId), isTrue);

    expect(bloc.state.items.first.content, 'https://openai.com');
    expect(
      bloc.state.items
          .firstWhere((item) => item.content.contains('+1 202 555 0199'))
          .isPinned,
      isTrue,
    );
  });

  test('undo restores the original clip and its locked status', () async {
    final original = ClipboardItem(
      id: 'original',
      content: 'Secret details',
      createdAt: DateTime(2024),
      isPinned: true,
      isLocked: true,
      folder: 'Work',
      tags: const ['project'],
    );
    final repository = _FakeClipboardRepository()..savedItems = [original];
    final bloc = ClipboardBloc(
      useCases: _buildUseCases(repository),
      enableClipboardTracking: false,
    );
    addTearDown(bloc.close);

    bloc.unlockClipForSession(original.id);
    final deleted = await bloc.deleteClip(original.id);
    expect(deleted, original);
    expect(repository.savedItems, isEmpty);

    await bloc.addClip('Another clip');
    expect(await bloc.restoreClip(deleted!), isTrue);
    expect(repository.savedItems.last, original);
    expect(bloc.state.isClipUnlocked(original), isFalse);
    expect(await bloc.restoreClip(original), isFalse);
  });

  test('failed deletion keeps the clip and can be retried', () async {
    final repository = _FakeClipboardRepository();
    final bloc = ClipboardBloc(
      useCases: _buildUseCases(repository),
      enableClipboardTracking: false,
    );
    addTearDown(bloc.close);

    await bloc.addClip('Original');
    final original = bloc.state.items.single;
    repository.rejectWrites = true;
    await expectLater(bloc.deleteClip(original.id), throwsStateError);
    expect(bloc.state.items.single, original);

    repository.rejectWrites = false;
    expect(await bloc.deleteClip(original.id), original);
    await bloc.addClip(original.content);
    expect(await bloc.restoreClip(original), isFalse);
    expect(bloc.state.items.single.id, isNot(original.id));
  });

  test('editing rejects duplicate content from another clip', () async {
    final bloc = ClipboardBloc(
      useCases: _buildUseCases(_FakeClipboardRepository()),
      enableClipboardTracking: false,
    );
    addTearDown(bloc.close);

    await bloc.addClip('Morning standup at 10');
    await bloc.addClip('https://flutter.dev');

    final noteId = bloc.state.items
        .firstWhere((item) => item.content == 'Morning standup at 10')
        .id;

    expect(
      await bloc.updateClip(id: noteId, content: 'https://flutter.dev'),
      isFalse,
    );
  });
}

ClipboardUseCases _buildUseCases(ClipboardRepository repository) {
  final sortItems = SortClipboardItems();

  return ClipboardUseCases(
    LoadClipboardItems(repository, sortItems),
    SaveClipboardItems(repository),
    ReadClipboardText(repository),
    WriteClipboardText(repository),
    AddClipboardItem(sortItems),
    UpdateClipboardItem(sortItems),
    ToggleClipboardPin(sortItems),
    ToggleClipboardLock(sortItems),
    const DeleteClipboardItem(),
  );
}

class _FakeClipboardRepository implements ClipboardRepository {
  Future<List<ClipboardItem>>? pendingLoad;
  List<ClipboardItem> savedItems = [];
  String? clipboardText;
  bool rejectWrites = false;

  @override
  Future<String?> readClipboardText() async => clipboardText;

  @override
  Future<void> writeClipboardText(String text) async {}

  @override
  Future<List<ClipboardItem>> loadItems() async =>
      pendingLoad ?? Future.value(savedItems);

  @override
  Future<void> saveItems(List<ClipboardItem> items) async {
    if (rejectWrites) throw StateError('Write rejected');
    savedItems = List.of(items);
  }
}
