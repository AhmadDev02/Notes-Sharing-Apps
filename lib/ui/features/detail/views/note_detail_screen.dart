import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/confirmation_dialog.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/custom_app_bar.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/note_category_label.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_fold_painter.dart';
import 'package:noteapps_ahmaddev02/ui/features/detail/view_models/note_detail_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/editor/views/note_editor_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// Clean reading view presenting the note as a full folded paper sheet.
class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({
    super.key,
    required this.initialNote,
    required this.noteRepository,
    required this.settingsViewModel,
  });

  final NoteModel initialNote;
  final NoteRepository noteRepository;
  final SettingsViewModel settingsViewModel;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late final NoteDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = NoteDetailViewModel(
      noteRepository: widget.noteRepository,
      initialNote: widget.initialNote,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openEdit() async {
    final result = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (context) => NoteEditorScreen(
          noteRepository: widget.noteRepository,
          settingsViewModel: widget.settingsViewModel,
          initialNote: _viewModel.note,
        ),
      ),
    );
    if (!mounted) return;
    if (result == true) {
      Navigator.of(context).pop();
    } else if (result is NoteModel) {
      _viewModel.applyUpdatedNote(result);
    }
  }

  Future<void> _confirmDelete() async {
    final note = _viewModel.note;
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Note',
      message:
          'Delete "${note.title.trim().isEmpty ? 'Untitled note' : note.title}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep Note',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final deleted = await _viewModel.deleteNote();
    if (!mounted) return;
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note deleted.')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete note. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final brightness = Theme.of(context).brightness;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final note = _viewModel.note;
        final sheetColor = colors.paperColorForId(note.colorId);
        final foldColor = colors.foldColorForSurface(sheetColor, brightness);
        final foldBackColor =
            colors.foldBackColorForSurface(sheetColor, brightness);

        return Scaffold(
          backgroundColor: colors.background,
          appBar: CustomAppBar(
            actions: <Widget>[
              IconButton(
                tooltip: note.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: _viewModel.toggleFavorite,
                icon: Icon(
                  Symbols.star_rounded,
                  fill: note.isFavorite ? 1.0 : 0.0,
                  color: note.isFavorite ? colors.starGold : colors.textPrimary,
                ),
              ),
              IconButton(
                tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
                onPressed: _viewModel.togglePin,
                icon: Icon(
                  Symbols.keep_rounded,
                  fill: note.isPinned ? 1.0 : 0.0,
                  color:
                      note.isPinned ? colors.primaryText : colors.textPrimary,
                ),
              ),
              IconButton(
                tooltip: 'Delete note',
                onPressed: _viewModel.isBusy ? null : _confirmDelete,
                icon: Icon(
                  Symbols.delete_rounded,
                  color: colors.dangerText,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openEdit,
            backgroundColor: colors.primaryAction,
            foregroundColor: colors.onPrimaryAction,
            icon: const Icon(Symbols.edit_rounded),
            label: const Text('Edit Note'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              child: CustomPaint(
                painter: PaperFoldPainter(
                  foldProgress: 0.25,
                  surfaceColor: sheetColor,
                  foldColor: foldColor,
                  foldBackColor: foldBackColor,
                  borderColor: colors.border,
                  shadowColor: colors.paperShadow,
                  brightness: brightness,
                  cornerRadius: 20,
                  baseFoldSize: 24,
                  maxExtraFold: 10,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          NoteCategoryLabel(
                            label: note.category,
                            highlighted: true,
                          ),
                          const Spacer(),
                          if (note.isPinned)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                'Pinned',
                                style: PaperTypography.metadata(
                                  colors.primaryText,
                                ),
                              ),
                            ),
                          if (note.isFavorite)
                            Text(
                              'Favorite',
                              style: PaperTypography.metadata(
                                colors.dangerText,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SelectableText(
                        note.title.trim().isEmpty
                            ? 'Untitled note'
                            : note.title.trim(),
                        style: PaperTypography.mainHeading(colors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: <Widget>[
                          Text(
                            'Created: ${NoteModel.formatDisplayDate(note.creationDate)}',
                            style:
                                PaperTypography.caption(colors.textSecondary),
                          ),
                          Text(
                            'Last updated: ${NoteModel.formatDisplayDate(note.updatedDate)}',
                            style:
                                PaperTypography.caption(colors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Divider(color: colors.border),
                      const SizedBox(height: 18),
                      SelectableText(
                        note.content.trim().isEmpty
                            ? 'This paper sheet has no content yet. Tap "Edit Note" to write.'
                            : note.content,
                        style: PaperTypography.body(
                          note.content.trim().isEmpty
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ).copyWith(height: 1.7),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
