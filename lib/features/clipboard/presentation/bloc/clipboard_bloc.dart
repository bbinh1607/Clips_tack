import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/clipboard_mutation_result.dart';
import 'package:clips_tack/features/clipboard/domain/usecases/clipboard_usecases.dart';
import 'package:injectable/injectable.dart';

import 'clipboard_state.dart';
export 'clipboard_state.dart';

part 'clipboard_event.dart';

@injectable
class ClipboardBloc extends Bloc<ClipboardEvent, ClipboardState> {
  @factoryMethod
  ClipboardBloc.create(ClipboardUseCases useCases) : this(useCases: useCases);

  ClipboardBloc({
    required ClipboardUseCases useCases,
    this.pollInterval = AppDuration.clipboardPolling,
    this.enableClipboardTracking = true,
  }) : _useCases = useCases,
       super(const ClipboardState()) {
    on<ClipboardEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
    add(const ClipboardStarted());
  }

  final ClipboardUseCases _useCases;
  final Duration pollInterval;
  final bool enableClipboardTracking;

  Timer? _poller;
  String? _lastObservedClipboard;
  bool _isSyncing = false;
  bool _historyLoaded = false;

  Future<void> _onEvent(
    ClipboardEvent event,
    Emitter<ClipboardState> emit,
  ) async {
    switch (event) {
      case ClipboardStarted():
        await _onStarted(event, emit);
      case ClipboardSearchChanged():
        _onSearchChanged(event, emit);
      case ClipboardFolderFilterChanged():
        _onFolderFilterChanged(event, emit);
      case ClipboardTagFilterChanged():
        _onTagFilterChanged(event, emit);
      case ClipboardMetadataFiltersCleared():
        _onMetadataFiltersCleared(event, emit);
      case ClipboardDraftRequested():
        await _onDraftRequested(event, emit);
      case ClipboardClipCopied():
        await _onClipCopied(event, emit);
      case ClipboardClipAdded():
        await _onClipAdded(event, emit);
      case ClipboardClipUpdated():
        await _onClipUpdated(event, emit);
      case ClipboardClipPinToggled():
        await _onClipPinToggled(event, emit);
      case ClipboardClipLockToggled():
        await _onClipLockToggled(event, emit);
      case ClipboardClipUnlockedForSession():
        _onClipUnlockedForSession(event, emit);
      case ClipboardClipDeleted():
        await _onClipDeleted(event, emit);
      case ClipboardClipRestored():
        await _completeMutation(
          event.completer,
          () => _saveMutation(
            _useCases.addItem.restore(
              item: event.item,
              currentItems: state.items,
            ),
            emit,
          ),
        );
    }
  }

  void setForeground(bool isForeground) {
    if (!isForeground) {
      _poller?.cancel();
      _poller = null;
      return;
    }
    if (!enableClipboardTracking || _poller != null || isClosed) return;

    _poller = Timer.periodic(pollInterval, (_) => unawaited(_syncClipboard()));
    unawaited(_syncClipboard());
  }

  /// Returns null for an empty clipboard and false for a duplicate.
  Future<bool?> saveCurrentClipboard() async {
    final content = _normalize(await _useCases.readClipboardText());
    if (content == null || isClosed) return null;
    final didSave = await addClip(content);
    _lastObservedClipboard = content;
    return didSave;
  }

  void setSearchQuery(String value) {
    add(ClipboardSearchChanged(value));
  }

  void setFolderFilter(String value) {
    add(ClipboardFolderFilterChanged(value));
  }

  void setTagFilter(String value) {
    add(ClipboardTagFilterChanged(value));
  }

  void clearMetadataFilters() {
    add(const ClipboardMetadataFiltersCleared());
  }

  Future<String?> loadClipboardDraft() {
    final completer = Completer<String?>();
    add(ClipboardDraftRequested(completer));
    return completer.future;
  }

  Future<void> copyClip(ClipboardItem item) {
    final completer = Completer<void>();
    add(ClipboardClipCopied(item: item, completer: completer));
    return completer.future;
  }

  Future<bool> addClip(
    String content, {
    String? folder,
    List<String> tags = const <String>[],
  }) {
    final completer = Completer<bool>();
    add(
      ClipboardClipAdded(
        content: content,
        folder: folder,
        tags: tags,
        completer: completer,
      ),
    );
    return completer.future;
  }

  Future<bool> updateClip({
    required String id,
    required String content,
    String? folder,
    List<String>? tags,
  }) {
    final completer = Completer<bool>();
    add(
      ClipboardClipUpdated(
        id: id,
        content: content,
        folder: folder,
        tags: tags,
        completer: completer,
      ),
    );
    return completer.future;
  }

  Future<bool> togglePin(String id) {
    final completer = Completer<bool>();
    add(ClipboardClipPinToggled(id, completer));
    return completer.future;
  }

  Future<bool> toggleLock(String id) {
    final completer = Completer<bool>();
    add(ClipboardClipLockToggled(id, completer));
    return completer.future;
  }

  void unlockClipForSession(String id) {
    add(ClipboardClipUnlockedForSession(id));
  }

  Future<ClipboardItem?> deleteClip(String id) {
    final completer = Completer<ClipboardItem?>();
    add(ClipboardClipDeleted(id, completer));
    return completer.future;
  }

  Future<bool> restoreClip(ClipboardItem item) {
    final completer = Completer<bool>();
    add(ClipboardClipRestored(item, completer));
    return completer.future;
  }

  Future<void> _onStarted(
    ClipboardStarted event,
    Emitter<ClipboardState> emit,
  ) async {
    try {
      final items = await _useCases.loadItems();
      emit(state.copyWith(items: items));
      _historyLoaded = true;
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  void _onSearchChanged(
    ClipboardSearchChanged event,
    Emitter<ClipboardState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onFolderFilterChanged(
    ClipboardFolderFilterChanged event,
    Emitter<ClipboardState> emit,
  ) {
    emit(state.copyWith(selectedFolder: event.folder.trim()));
  }

  void _onTagFilterChanged(
    ClipboardTagFilterChanged event,
    Emitter<ClipboardState> emit,
  ) {
    emit(state.copyWith(selectedTag: event.tag.trim()));
  }

  void _onMetadataFiltersCleared(
    ClipboardMetadataFiltersCleared event,
    Emitter<ClipboardState> emit,
  ) {
    emit(state.copyWith(selectedFolder: '', selectedTag: ''));
  }

  Future<void> _onDraftRequested(
    ClipboardDraftRequested event,
    Emitter<ClipboardState> emit,
  ) async {
    try {
      event.completer.complete(_normalize(await _useCases.readClipboardText()));
    } catch (_) {
      event.completer.complete(null);
    }
  }

  Future<void> _onClipCopied(
    ClipboardClipCopied event,
    Emitter<ClipboardState> emit,
  ) async {
    try {
      final item = state.itemById(event.item.id);
      if (item == null || !state.isClipUnlocked(item)) {
        throw StateError('Clip is unavailable');
      }
      final normalized = _normalize(item.content);
      if (normalized == null) {
        throw StateError('Clip is empty');
      }
      await _useCases.writeClipboardText(normalized);
      _lastObservedClipboard = normalized;
      event.completer.complete();
    } catch (error, stackTrace) {
      event.completer.completeError(error, stackTrace);
    }
  }

  Future<void> _onClipAdded(
    ClipboardClipAdded event,
    Emitter<ClipboardState> emit,
  ) => _completeMutation(
    event.completer,
    () => _saveMutation(
      _useCases.addItem(
        content: event.content,
        currentItems: state.items,
        folder: event.folder,
        tags: event.tags,
      ),
      emit,
    ),
  );

  Future<void> _onClipUpdated(
    ClipboardClipUpdated event,
    Emitter<ClipboardState> emit,
  ) => _completeMutation(
    event.completer,
    () => _saveMutation(
      _useCases.updateItem(
        id: event.id,
        content: event.content,
        currentItems: state.items,
        folder: event.folder,
        tags: event.tags,
      ),
      emit,
    ),
  );

  Future<void> _onClipPinToggled(
    ClipboardClipPinToggled event,
    Emitter<ClipboardState> emit,
  ) => _completeMutation(
    event.completer,
    () => _saveMutation(
      _useCases.togglePin(id: event.id, currentItems: state.items),
      emit,
    ),
  );

  Future<void> _onClipLockToggled(
    ClipboardClipLockToggled event,
    Emitter<ClipboardState> emit,
  ) => _completeMutation(event.completer, () async {
    final item = state.itemById(event.id);
    if (item == null || !state.isClipUnlocked(item)) return false;
    return _saveMutation(
      _useCases.toggleLock(id: event.id, currentItems: state.items),
      emit,
      revokeUnlockFor: event.id,
    );
  });

  void _onClipUnlockedForSession(
    ClipboardClipUnlockedForSession event,
    Emitter<ClipboardState> emit,
  ) {
    final hasClip = state.items.any(
      (item) => item.id == event.id && item.isLocked,
    );
    if (!hasClip) {
      return;
    }

    emit(state.copyWith(unlockedClipIds: {...state.unlockedClipIds, event.id}));
  }

  Future<void> _onClipDeleted(
    ClipboardClipDeleted event,
    Emitter<ClipboardState> emit,
  ) => _completeMutation(event.completer, () async {
    final item = state.itemById(event.id);
    if (item == null) return null;
    final didDelete = await _saveMutation(
      _useCases.deleteItem(id: event.id, currentItems: state.items),
      emit,
      revokeUnlockFor: event.id,
    );
    return didDelete ? item : null;
  });

  Future<bool> _saveMutation(
    ClipboardMutationResult result,
    Emitter<ClipboardState> emit, {
    String? revokeUnlockFor,
  }) async {
    if (!_historyLoaded) throw StateError('Clipboard history failed to load');
    if (!result.didChange) return false;

    await _useCases.saveItems(result.items);
    emit(
      state.copyWith(
        items: result.items,
        unlockedClipIds: {...state.unlockedClipIds}..remove(revokeUnlockFor),
      ),
    );
    return true;
  }

  Future<void> _completeMutation<T>(
    Completer<T> completer,
    Future<T> Function() mutate,
  ) async {
    try {
      completer.complete(await mutate());
    } catch (error, stackTrace) {
      completer.completeError(error, stackTrace);
    }
  }

  Future<void> _syncClipboard() async {
    if (_isSyncing || isClosed) return;
    _isSyncing = true;
    final poller = _poller;
    try {
      final normalized = _normalize(await _useCases.readClipboardText());
      if (poller != _poller || isClosed) return;
      if (normalized != null && normalized != _lastObservedClipboard) {
        await addClip(normalized);
        _lastObservedClipboard = normalized;
      }
    } catch (_) {
      // Leave the clipboard entry eligible for retry on the next poll.
    } finally {
      _isSyncing = false;
    }
  }

  String? _normalize(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  @override
  Future<void> close() {
    setForeground(false);
    return super.close();
  }
}
