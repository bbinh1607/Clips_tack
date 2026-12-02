import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> showClipboardFilters(BuildContext context) {
  final bloc = context.read<ClipboardBloc>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => BlocBuilder<ClipboardBloc, ClipboardState>(
      bloc: bloc,
      builder: (context, state) {
        final l10n = context.l10n;
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              0,
              AppSpace.screen,
              AppSpace.screen,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.clipFiltersTitle, style: context.text.titleLarge),
                const SizedBox(height: AppSpace.xxl),
                _MetadataDropdown(
                  label: l10n.clipFolderLabel,
                  allLabel: l10n.allClipsFilter,
                  selected: state.activeFolder,
                  choices: state.folders,
                  onChanged: bloc.setFolderFilter,
                ),
                const SizedBox(height: AppSpace.lg),
                _MetadataDropdown(
                  label: l10n.clipTagsLabel,
                  allLabel: l10n.allClipsFilter,
                  selected: state.activeTag,
                  choices: state.tags,
                  onChanged: bloc.setTagFilter,
                ),
                const SizedBox(height: AppSpace.lg),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: state.hasMetadataFilter
                        ? bloc.clearMetadataFilters
                        : null,
                    child: Text(l10n.clearClipFiltersAction),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _MetadataDropdown extends StatelessWidget {
  const _MetadataDropdown({
    required this.label,
    required this.allLabel,
    required this.selected,
    required this.choices,
    required this.onChanged,
  });

  final String label;
  final String allLabel;
  final String selected;
  final List<String> choices;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = {
      '': '',
      for (final choice in choices) choice.toLowerCase(): choice,
    };
    final selectedKey = selected.toLowerCase();
    options.putIfAbsent(selectedKey, () => selected);

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: selectedKey,
          items: [
            for (final option in options.entries)
              DropdownMenuItem(
                value: option.key,
                child: Text(
                  option.key.isEmpty ? allLabel : option.value,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: options.length == 1
              ? null
              : (key) {
                  if (key != null && key != selectedKey) {
                    onChanged(options[key]!);
                  }
                },
        ),
      ),
    );
  }
}
