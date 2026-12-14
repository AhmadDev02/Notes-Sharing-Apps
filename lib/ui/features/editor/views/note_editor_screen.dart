import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/confirmation_dialog.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/custom_app_bar.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_surface.dart';
import 'package:noteapps_ahmaddev02/ui/features/editor/view_models/note_editor_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// Distraction-free paper writing screen supporting autosave, ruled lines,
/// categories, paper tints, favorite/pin toggles, and unsaved-change protection.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({
    super.key,
    required this.noteRepository,
    required this.settingsViewModel,
    this.initialNote,
  });

  final NoteRepository noteRepository;
  final SettingsViewModel settingsViewModel;
  final NoteModel? initialNote;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final NoteEditorViewModel _viewModel;
  late bool _showRuledLines;
  final FocusNode _contentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _showRuledLines = widget.settingsViewModel.state.ruledLinesEnabled;
    _viewModel = NoteEditorViewModel(
      noteRepository: widget.noteRepository,
      initialNote: widget.initialNote,
      autosaveEnabled: widget.settingsViewModel.state.autosaveEnabled,
      paletteLength: PaperColors.light.paperTints.length,
    );
  }

  @override
  void dispose() {
    _contentFocusNode.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<bool> _handleBackNavigation() async {
    if (!_viewModel.hasUnsavedChanges) return true;

    final action = await showDialog<_UnsavedAction>(
      context: context,
      builder: (dialogContext) {
        final colors = PaperColors.of(dialogContext);
        return AlertDialog(
          title: Text(
            'Unsaved Changes',
            style: PaperTypography.sectionHeading(colors.textPrimary),
          ),
          content: Text(
            'You have edits that have not been saved yet. Save before leaving?',
            style: PaperTypography.body(colors.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_UnsavedAction.discard),
              child: const Text('Discard'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_UnsavedAction.cancel),
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_UnsavedAction.save),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (action == _UnsavedAction.discard) return true;
    if (action == _UnsavedAction.save) {
      final saved = await _viewModel.save();
      return saved;
    }
    return false;
  }

  void _insertLinePrefix(String prefix) {
    final controller = _viewModel.contentController;
    final text = controller.text;
    final selection = controller.selection;
    final offset = selection.isValid ? selection.baseOffset : text.length;
    final needsNewLine = offset > 0 && text[offset - 1] != '\n';
    final insertion = needsNewLine ? '\n$prefix' : prefix;
    final updatedText = text.replaceRange(offset, offset, insertion);
    controller.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: offset + insertion.length),
    );
    _contentFocusNode.requestFocus();
  }

  Future<void> _handleSaveTap() async {
    final ok = await _viewModel.save();
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note saved to notebook.')),
      );
    } else if (_viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_viewModel.errorMessage!)),
      );
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Note',
      message: 'Delete this paper sheet permanently?',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await _viewModel.deleteNote();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final sheetColor = colors.paperColorForId(_viewModel.colorId);
        return PopScope(
          canPop: !_viewModel.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final shouldPop = await _handleBackNavigation();
            if (shouldPop && context.mounted) {
              Navigator.of(context).pop(_viewModel.currentNote);
            }
          },
          child: Scaffold(
            backgroundColor: colors.background,
            resizeToAvoidBottomInset: true,
            appBar: CustomAppBar(
              backgroundColor: colors.background,
              onBack: () async {
                if (!_viewModel.hasUnsavedChanges) {
                  Navigator.of(context).pop(_viewModel.currentNote);
                  return;
                }
                final shouldPop = await _handleBackNavigation();
                if (shouldPop && context.mounted) {
                  Navigator.of(context).pop(_viewModel.currentNote);
                }
              },
              titleWidget: _SaveStatusIndicator(status: _viewModel.saveStatus),
              actions: <Widget>[
                TextButton.icon(
                  onPressed: _viewModel.saveStatus == EditorSaveStatus.saving
                      ? null
                      : _handleSaveTap,
                  icon: const Icon(Symbols.check_rounded, size: 18),
                  label: const Text('Save'),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More options',
                  icon: Icon(
                    Symbols.more_horiz_rounded,
                    color: colors.textPrimary,
                  ),
                  onSelected: (value) {
                    if (value == 'ruled') {
                      setState(() => _showRuledLines = !_showRuledLines);
                    } else if (value == 'delete') {
                      _handleDelete();
                    }
                  },
                  itemBuilder: (context) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'ruled',
                      child: Row(
                        children: <Widget>[
                          Icon(
                            _showRuledLines
                                ? Symbols.check_box_rounded
                                : Symbols.check_box_outline_blank_rounded,
                            size: 20,
                            color: colors.primaryText,
                          ),
                          const SizedBox(width: 10),
                          const Text('Ruled paper lines'),
                        ],
                      ),
                    ),
                    if (_viewModel.isEditing)
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Symbols.delete_rounded,
                              size: 20,
                              color: colors.dangerText,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Delete note',
                              style: TextStyle(color: colors.dangerText),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            body: Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: PaperSurface(
                      color: sheetColor,
                      showRuledLines: _showRuledLines,
                      padding: const EdgeInsets.fromLTRB(38, 20, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _CategorySelectorRow(
                            selectedCategory: _viewModel.category,
                            onSelect: _viewModel.setCategory,
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _viewModel.titleController,
                            textCapitalization: TextCapitalization.sentences,
                            style: PaperTypography.mainHeading(colors.textPrimary)
                                .copyWith(fontSize: 24),
                            maxLines: null,
                            decoration: InputDecoration(
                              hintText: 'Note title...',
                              hintStyle: PaperTypography.mainHeading(
                                colors.textSecondary.withValues(alpha: 0.7),
                              ).copyWith(fontSize: 24),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            children: <Widget>[
                              Text(
                                'Created ${NoteModel.formatDisplayDate(_viewModel.creationDate)}',
                                style: PaperTypography.metadata(
                                  colors.textSecondary,
                                ),
                              ),
                              Text(
                                'Updated ${NoteModel.formatDisplayDate(_viewModel.updatedDate)}',
                                style: PaperTypography.metadata(
                                  colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(color: colors.border),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 280),
                            child: TextField(
                              controller: _viewModel.contentController,
                              focusNode: _contentFocusNode,
                              keyboardType: TextInputType.multiline,
                              textCapitalization: TextCapitalization.sentences,
                              maxLines: null,
                              style: PaperTypography.body(colors.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Start writing on this paper sheet...',
                                hintStyle:
                                    PaperTypography.body(colors.textSecondary),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _EditorToolbar(
                  isFavorite: _viewModel.isFavorite,
                  isPinned: _viewModel.isPinned,
                  selectedColorId: _viewModel.colorId,
                  paperTints: colors.paperTints,
                  onToggleFavorite: _viewModel.toggleFavorite,
                  onTogglePin: _viewModel.togglePin,
                  onSelectColor: _viewModel.setColorId,
                  onInsertBullet: () => _insertLinePrefix('- '),
                  onInsertChecklist: () => _insertLinePrefix('- [ ] '),
                  onInsertHeading: () => _insertLinePrefix('# '),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _UnsavedAction { save, discard, cancel }

class _SaveStatusIndicator extends StatelessWidget {
  const _SaveStatusIndicator({required this.status});

  final EditorSaveStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final IconData icon;
    final String label;
    final Color tint;

    switch (status) {
      case EditorSaveStatus.idle:
        icon = Symbols.edit_rounded;
        label = 'New sheet';
        tint = colors.textSecondary;
      case EditorSaveStatus.unsaved:
        icon = Symbols.pending_rounded;
        label = 'Unsaved';
        tint = colors.warningText;
      case EditorSaveStatus.saving:
        icon = Symbols.sync_rounded;
        label = 'Saving...';
        tint = colors.primaryText;
      case EditorSaveStatus.saved:
        icon = Symbols.cloud_done_rounded;
        label = 'Saved';
        tint = colors.successText;
      case EditorSaveStatus.error:
        icon = Symbols.error_rounded;
        label = 'Save error';
        tint = colors.dangerText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.paperSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: tint),
          const SizedBox(width: 6),
          Text(
            label,
            style: PaperTypography.caption(tint).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySelectorRow extends StatelessWidget {
  const _CategorySelectorRow({
    required this.selectedCategory,
    required this.onSelect,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final categories = <String>{
      ...NoteModel.presetCategories,
      selectedCategory,
    }.toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final isSelected = category == selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: 'Category $category',
              child: Material(
                color: isSelected ? colors.primarySoft : colors.paperSecondary,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => onSelect(category),
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Text(
                        category,
                        style: PaperTypography.caption(
                          isSelected ? colors.primaryText : colors.textSecondary,
                        ).copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EditorToolbar extends StatelessWidget {
  const _EditorToolbar({
    required this.isFavorite,
    required this.isPinned,
    required this.selectedColorId,
    required this.paperTints,
    required this.onToggleFavorite,
    required this.onTogglePin,
    required this.onSelectColor,
    required this.onInsertBullet,
    required this.onInsertChecklist,
    required this.onInsertHeading,
  });

  final bool isFavorite;
  final bool isPinned;
  final int selectedColorId;
  final List<Color> paperTints;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTogglePin;
  final ValueChanged<int> onSelectColor;
  final VoidCallback onInsertBullet;
  final VoidCallback onInsertChecklist;
  final VoidCallback onInsertHeading;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        bottomPadding > 0 ? bottomPadding : 10,
      ),
      decoration: BoxDecoration(
        color: colors.paperSurface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: isFavorite ? 'Remove favorite' : 'Mark favorite',
              onPressed: onToggleFavorite,
              icon: Icon(
                Symbols.star_rounded,
                fill: isFavorite ? 1.0 : 0.0,
                color: isFavorite ? colors.starGold : colors.textSecondary,
              ),
            ),
            IconButton(
              tooltip: isPinned ? 'Unpin note' : 'Pin note',
              onPressed: onTogglePin,
              icon: Icon(
                Symbols.keep_rounded,
                fill: isPinned ? 1.0 : 0.0,
                color: isPinned ? colors.primaryText : colors.textSecondary,
              ),
            ),
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: colors.border,
            ),
            IconButton(
              tooltip: 'Insert heading',
              onPressed: onInsertHeading,
              icon: Icon(Symbols.title_rounded, color: colors.textPrimary),
            ),
            IconButton(
              tooltip: 'Insert bullet item',
              onPressed: onInsertBullet,
              icon: Icon(
                Symbols.format_list_bulleted_rounded,
                color: colors.textPrimary,
              ),
            ),
            IconButton(
              tooltip: 'Insert checklist item',
              onPressed: onInsertChecklist,
              icon: Icon(
                Symbols.checklist_rounded,
                color: colors.textPrimary,
              ),
            ),
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: colors.border,
            ),
            ...List<Widget>.generate(paperTints.length, (index) {
              final isSelected =
                  (selectedColorId % paperTints.length) == index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: 'Paper tint ${index + 1}',
                  child: InkWell(
                    onTap: () => onSelectColor(index),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: paperTints[index],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? colors.primaryAction
                              : colors.border,
                          width: isSelected ? 2.2 : 1.2,
                        ),
                      ),
                      child: isSelected
                          ? Icon(
                              Symbols.check_rounded,
                              size: 16,
                              color: colors.primaryText,
                            )
                          : null,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
