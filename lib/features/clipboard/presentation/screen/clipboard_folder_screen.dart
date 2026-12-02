import 'dart:async';

import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/widgets/app_text.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:clips_tack/features/clipboard/presentation/utils/clipboard_actions.dart';
import 'package:clips_tack/features/clipboard/presentation/utils/relative_time_formatter.dart';
import 'package:clips_tack/features/clipboard/presentation/widgets/clipboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClipboardFolderScreen extends StatefulWidget {
  const ClipboardFolderScreen({super.key});

  @override
  State<ClipboardFolderScreen> createState() => _ClipboardFolderScreenState();
}

class _ClipboardFolderScreenState extends State<ClipboardFolderScreen> {
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  String? _selectedFolder;

  @override
  void initState() {
    super.initState();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actions = ClipboardActions(context);
    return BlocBuilder<ClipboardBloc, ClipboardState>(
      builder: (context, state) {
        final selectedFolder = _selectedFolder;

        if (selectedFolder == null) {
          return _FolderListView(
            folders: state.folders,
            items: state.items,
            onFolderSelected: (folder) {
              setState(() {
                _selectedFolder = folder;
              });
            },
          );
        }

        final folderItems = state.items
            .where((item) => item.matchesFolder(selectedFolder))
            .toList(growable: false);

        return _FolderDetailView(
          folder: selectedFolder,
          items: folderItems,
          now: _now,
          onBack: () {
            setState(() {
              _selectedFolder = null;
            });
          },
          onOpenItem: (item, sourceRect) => actions.open(
            item,
            sourceRect,
            items: (state) => state.items
                .where((item) => item.matchesFolder(selectedFolder))
                .toList(growable: false),
          ),
          onShowItemActions: actions.showMenu,
          unlockedClipIds: state.unlockedClipIds,
        );
      },
    );
  }
}

class _FolderListView extends StatelessWidget {
  const _FolderListView({
    required this.folders,
    required this.items,
    required this.onFolderSelected,
  });

  final List<String> folders;
  final List<ClipboardItem> items;
  final ValueChanged<String> onFolderSelected;

  @override
  Widget build(BuildContext context) {
    if (folders.isEmpty) {
      return _FolderEmptyState(message: context.l10n.emptyFoldersMessage);
    }

    return ListView.separated(
      padding: AppInsets.pageWithBottomNav,
      itemBuilder: (context, index) {
        final folder = folders[index];
        final count = items.where((item) => item.matchesFolder(folder)).length;

        return _FolderTile(
          folder: folder,
          countLabel: context.l10n.folderClipCount(count),
          onTap: () => onFolderSelected(folder),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: AppSpace.lg),
      itemCount: folders.length,
    );
  }
}

class _FolderDetailView extends StatelessWidget {
  const _FolderDetailView({
    required this.folder,
    required this.items,
    required this.now,
    required this.onBack,
    required this.onOpenItem,
    required this.onShowItemActions,
    required this.unlockedClipIds,
  });

  final String folder;
  final List<ClipboardItem> items;
  final DateTime now;
  final VoidCallback onBack;
  final Set<String> unlockedClipIds;
  final Future<void> Function(ClipboardItem item, Rect? sourceRect) onOpenItem;
  final Future<void> Function(ClipboardItem item) onShowItemActions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: AppInsets.sectionHeader,
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: onBack,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.titleMedium(folder),
                    const SizedBox(height: AppSpace.xs),
                    AppText.bodySmall(
                      context.l10n.folderClipCount(items.length),
                      color: Color.lerp(
                        context.colors.onSurface,
                        context.colors.surface,
                        AppOpacity.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? _FolderEmptyState(message: context.l10n.emptyFolderClipsMessage)
              : ListView.separated(
                  padding: AppInsets.listWithFab,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return ClipboardCard(
                      item: item,
                      isUnlocked:
                          !item.isLocked || unlockedClipIds.contains(item.id),
                      relativeTime: formatRelativeTime(
                        context,
                        item.createdAt,
                        now,
                      ),
                      onTap: (sourceRect) => onOpenItem(item, sourceRect),
                      onLongPress: () => onShowItemActions(item),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpace.lg),
                  itemCount: items.length,
                ),
        ),
      ],
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({
    required this.folder,
    required this.countLabel,
    required this.onTap,
  });

  final String folder;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = Color.lerp(
      context.colors.outline,
      context.colors.surface,
      AppOpacity.strongOutline,
    )!;

    return Material(
      color: Color.lerp(
        context.colors.surface,
        context.colors.primary,
        AppOpacity.subtleSurface,
      ),
      borderRadius: AppRadius.large,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.large,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.large,
            border: Border.all(color: borderColor),
          ),
          child: Padding(
            padding: AppInsets.panel,
            child: Row(
              children: [
                Container(
                  width: AppSize.iconContainer,
                  height: AppSize.iconContainer,
                  decoration: BoxDecoration(
                    color: Color.lerp(
                      context.colors.surface,
                      context.colors.primary,
                      AppOpacity.tintedSurface,
                    ),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: context.colors.primary,
                    size: AppSize.iconMedium,
                  ),
                ),
                const SizedBox(width: AppSpace.xxl),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.titleMedium(
                        folder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      AppText.bodySmall(
                        countLabel,
                        color: Color.lerp(
                          context.colors.onSurface,
                          context.colors.surface,
                          AppOpacity.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FolderEmptyState extends StatelessWidget {
  const _FolderEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.panel),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_off_rounded,
              size: AppSize.emptyStateIcon,
              color: Color.lerp(
                context.colors.onSurface,
                context.colors.surface,
                AppOpacity.mutedText,
              ),
            ),
            const SizedBox(height: AppSpace.xxl),
            AppText.bodyLarge(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
