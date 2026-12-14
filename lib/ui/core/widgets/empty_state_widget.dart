import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_fold_painter.dart';

/// Informative empty state rendered as a minimalist folded-paper notebook illustration.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final brightness = Theme.of(context).brightness;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 96,
                height: 112,
                child: CustomPaint(
                  painter: PaperFoldPainter(
                    foldProgress: 0.35,
                    surfaceColor: colors.paperSurface,
                    foldColor: colors.paperFold,
                    foldBackColor: colors.paperFoldBack,
                    borderColor: colors.border,
                    shadowColor: colors.paperShadow,
                    brightness: brightness,
                    baseFoldSize: 22,
                    maxExtraFold: 10,
                  ),
                  child: Center(
                    child: Icon(
                      icon ?? Symbols.description_rounded,
                      size: 32,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: PaperTypography.sectionHeading(colors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: PaperTypography.body(colors.textSecondary),
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Symbols.add_rounded, size: 20),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
