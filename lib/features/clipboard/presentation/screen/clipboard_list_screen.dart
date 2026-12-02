import 'dart:async';

import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/platform/mobile_shortcut_channel.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:clips_tack/features/clipboard/presentation/utils/clipboard_actions.dart';
import 'package:clips_tack/features/clipboard/presentation/widgets/clipboard_filters_sheet.dart';
import 'package:clips_tack/features/clipboard/presentation/widgets/clipboard_list_content.dart';
import 'package:clips_tack/features/clipboard/presentation/widgets/clipboard_list_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ClipboardListMode { history, starred }

const String _searchHistoryPrefsKey = 'clip_stack_search_history';
const int _maxSearchHistoryItems = 8;

class ClipboardListScreen extends StatefulWidget {
  const ClipboardListScreen({required this.mode, super.key});

  final ClipboardListMode mode;

  @override
  State<ClipboardListScreen> createState() => _ClipboardListScreenState();
}

class _ClipboardListScreenState extends State<ClipboardListScreen> {
  late final SearchController _searchController;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  List<String> _searchHistory = const [];
  bool _isSearchOpen = false;
  late String _searchText;

  bool get _pinnedOnly => widget.mode == ClipboardListMode.starred;

  @override
  void initState() {
    super.initState();
    _searchText = context.read<ClipboardBloc>().state.searchQuery;
    _searchController = SearchController()
      ..text = _searchText
      ..addListener(_onSearchChanged);
    MobileShortcutChannel.searchFocusRequests.addListener(
      _handleExternalSearchFocusRequest,
    );
    _loadSearchHistory();

    _clockTimer = Timer.periodic(AppDuration.relativeTimeTicker, (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    MobileShortcutChannel.searchFocusRequests.removeListener(
      _handleExternalSearchFocusRequest,
    );
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final text = _searchController.text;
    if (_searchText == text) return;
    _searchText = text;
    context.read<ClipboardBloc>().setSearchQuery(text);
  }

  Future<void> _openSearchView() async {
    if (_isSearchOpen) return;
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );

    _isSearchOpen = true;
    try {
      await showClipboardSearch(
        context: context,
        searchController: _searchController,
        pinnedOnly: _pinnedOnly,
        searchHistory: _searchHistory,
        onSubmitSearch: _recordSearch,
        onRemoveSearchHistory: _removeSearchHistory,
        onOpenItem: _openItem,
      );
    } finally {
      _isSearchOpen = false;
    }
  }

  void _handleExternalSearchFocusRequest() {
    if (_pinnedOnly) {
      return;
    }

    _openSearchView();
  }

  void _clearSearchOrUnfocus() {
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
      return;
    }

    context.hideKeyboard();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }

    setState(() {
      _searchHistory =
          prefs.getStringList(_searchHistoryPrefsKey) ?? const <String>[];
    });
  }

  Future<void> _recordSearch(String query) async {
    final normalized = query.trim();
    if (!mounted || normalized.isEmpty) {
      return;
    }

    final nextHistory = [
      normalized,
      ..._searchHistory.where(
        (entry) => entry.toLowerCase() != normalized.toLowerCase(),
      ),
    ].take(_maxSearchHistoryItems).toList(growable: false);

    setState(() {
      _searchHistory = nextHistory;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_searchHistoryPrefsKey, nextHistory);
  }

  Future<void> _removeSearchHistory(String query) async {
    if (!mounted) return;
    final nextHistory = _searchHistory
        .where((entry) => entry != query)
        .toList(growable: false);

    setState(() {
      _searchHistory = nextHistory;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_searchHistoryPrefsKey, nextHistory);
  }

  Future<void> _openItem(ClipboardItem item, Rect? sourceRect) async {
    if (!mounted) return;
    context.hideKeyboard();
    await ClipboardActions(context).open(
      item,
      sourceRect,
      items: (state) => state.visibleItems(pinnedOnly: _pinnedOnly),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = ClipboardActions(context);
    return Focus(
      autofocus: true,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.keyF, control: true):
              _openSearchView,
          const SingleActivator(LogicalKeyboardKey.keyF, meta: true):
              _openSearchView,
          const SingleActivator(LogicalKeyboardKey.escape):
              _clearSearchOrUnfocus,
        },
        child: BlocListener<ClipboardBloc, ClipboardState>(
          listenWhen: (previous, current) =>
              !_isSearchOpen &&
              previous.searchQuery != current.searchQuery &&
              current.searchQuery != _searchController.text,
          listener: (context, state) {
            _searchText = state.searchQuery;
            _searchController.value = TextEditingValue(
              text: state.searchQuery,
              selection: TextSelection.collapsed(
                offset: state.searchQuery.length,
              ),
            );
          },
          child: BlocBuilder<ClipboardBloc, ClipboardState>(
            builder: (context, state) {
              final l10n = context.l10n;
              final source = _pinnedOnly ? state.pinnedItems : state.items;
              final visibleItems = state.visibleItems(pinnedOnly: _pinnedOnly);
              final label = _pinnedOnly
                  ? l10n.pinnedSnippetsTitle
                  : l10n.recentSnippetsTitle;
              final helper = _pinnedOnly
                  ? l10n.pinnedSnippetsHelper
                  : l10n.recentSnippetsHelper;

              return Column(
                children: [
                  ClipboardListHeader(
                    searchController: _searchController,
                    hasSearchQuery: state.hasSearchQuery,
                    title: label,
                    helper: helper,
                    countLabel: l10n.itemCount(visibleItems.length),
                    onOpenSearch: _openSearchView,
                    hasMetadataFilter: state.hasMetadataFilter,
                    onOpenFilters: () => showClipboardFilters(context),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: AppDuration.short,
                      child: ClipboardListContent(
                        modeName: widget.mode.name,
                        pinnedOnly: _pinnedOnly,
                        allItemsEmpty: state.items.isEmpty,
                        source: source,
                        visibleItems: visibleItems,
                        unlockedClipIds: state.unlockedClipIds,
                        hasActiveFilters: state.hasActiveFilters,
                        now: _now,
                        onOpenItem: _openItem,
                        onShowItemActions: actions.showMenu,
                        onCopyItem: actions.copy,
                        onTogglePin: actions.togglePin,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
