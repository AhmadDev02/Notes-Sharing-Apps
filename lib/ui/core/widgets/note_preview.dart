import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/folded_paper_card.dart';

/// Convenience wrapper rendering a [NoteModel] with [FoldedPaperCard] and
/// optional quick-action context menu support.
class NotePreview extends StatelessWidget {
  const NotePreview({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.onToggleFavorite,
    this.onTogglePin,
    this.compact = false,
  });

  final NoteModel note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onTogglePin;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return FoldedPaperCard(
      note: note,
      onTap: onTap,
      onLongPress: onLongPress,
      onToggleFavorite: onToggleFavorite,
      onTogglePin: onTogglePin,
      compact: compact,
    );
  }
}
