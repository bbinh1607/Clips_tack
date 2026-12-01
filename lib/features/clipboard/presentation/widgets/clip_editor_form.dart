import 'package:clips_tack/core/constants/app_constants.dart';
import 'package:clips_tack/core/extensions/context_ext.dart';
import 'package:clips_tack/core/widgets/app_button.dart';
import 'package:clips_tack/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

class ClipEditorForm extends StatelessWidget {
  const ClipEditorForm({
    required this.controller,
    required this.folderController,
    required this.tagsController,
    required this.availableFolders,
    required this.isEditing,
    required this.canSave,
    required this.onSave,
    super.key,
  });

  final TextEditingController controller;
  final TextEditingController folderController;
  final TextEditingController tagsController;
  final List<String> availableFolders;
  final bool isEditing;
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final buttonLabel = isEditing ? l10n.updateClipButton : l10n.saveClipButton;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.bodyLarge(
          isEditing ? l10n.editorEditDescription : l10n.editorCreateDescription,
        ),
        const SizedBox(height: AppSpace.xxl),
        AppText.titleMedium(l10n.editorOrganizationTitle),
        const SizedBox(height: AppSpace.lg),
        _FolderSelector(
          controller: folderController,
          availableFolders: availableFolders,
        ),
        const SizedBox(height: AppSpace.lg),
        TextField(
          controller: tagsController,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.clipTagsLabel,
            hintText: l10n.editorTagsHint,
            prefixIcon: const Icon(Icons.local_offer_rounded),
          ),
          onSubmitted: (_) {
            if (canSave) {
              onSave();
            }
          },
        ),
        const SizedBox(height: AppSpace.xxl),
        Expanded(
          child: TextField(
            controller: controller,
            autofocus: true,
            expands: true,
            maxLines: null,
            minLines: null,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              hintText: l10n.editorHint,
              alignLabelWithHint: true,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xxl),
        AppButton.primary(
          label: buttonLabel,
          leadingIcon: Icons.save_rounded,
          onPressed: canSave ? onSave : null,
        ),
      ],
    );
  }
}

class _FolderSelector extends StatefulWidget {
  const _FolderSelector({
    required this.controller,
    required this.availableFolders,
  });

  final TextEditingController controller;
  final List<String> availableFolders;

  @override
  State<_FolderSelector> createState() => _FolderSelectorState();
}

class _FolderSelectorState extends State<_FolderSelector> {
  late bool _isCreating;

  @override
  void initState() {
    super.initState();
    _isCreating = _shouldStartInCreateMode();
  }

  @override
  void didUpdateWidget(covariant _FolderSelector oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.availableFolders.isEmpty &&
        widget.availableFolders.isNotEmpty &&
        widget.controller.text.trim().isEmpty) {
      _isCreating = false;
    }
  }

  bool _shouldStartInCreateMode() {
    if (widget.availableFolders.isEmpty) {
      return true;
    }

    final folder = widget.controller.text.trim();
    return folder.isNotEmpty && !_containsFolder(folder);
  }

  bool _containsFolder(String folder) {
    return widget.availableFolders.any(
      (item) => item.trim().toLowerCase() == folder.trim().toLowerCase(),
    );
  }

  String? _selectedFolder() {
    final folder = widget.controller.text.trim();
    if (folder.isEmpty) {
      return null;
    }

    for (final item in widget.availableFolders) {
      if (item.trim().toLowerCase() == folder.toLowerCase()) {
        return item;
      }
    }

    return null;
  }

  void _showCreateField() {
    setState(() {
      _isCreating = true;
      widget.controller.clear();
    });
  }

  void _showExistingFolders() {
    setState(() {
      _isCreating = false;
      widget.controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_isCreating || widget.availableFolders.isEmpty) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.clipFolderLabel,
                hintText: l10n.editorFolderHint,
                prefixIcon: const Icon(Icons.create_new_folder_rounded),
              ),
            ),
          ),
          if (widget.availableFolders.isNotEmpty) ...[
            const SizedBox(width: AppSpace.lg),
            TextButton(
              onPressed: _showExistingFolders,
              child: Text(l10n.chooseExistingFolderAction),
            ),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: _selectedFolder(),
            decoration: InputDecoration(
              labelText: l10n.clipFolderLabel,
              hintText: l10n.editorSelectFolderHint,
              prefixIcon: const Icon(Icons.folder_rounded),
            ),
            items: [
              for (final folder in widget.availableFolders)
                DropdownMenuItem<String>(
                  value: folder,
                  child: Text(
                    folder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              widget.controller.text = value ?? '';
            },
          ),
        ),
        const SizedBox(width: AppSpace.lg),
        TextButton.icon(
          onPressed: _showCreateField,
          icon: const Icon(Icons.create_new_folder_rounded),
          label: Text(l10n.createFolderAction),
        ),
      ],
    );
  }
}
