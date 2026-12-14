import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';

/// Compact soft-pastel pill label showing a note's category.
class NoteCategoryLabel extends StatelessWidget {
  const NoteCategoryLabel({
    super.key,
    required this.label,
    this.highlighted = false,
  });

  final String label;
  final bool highlighted;

  ({Color bg, Color fg}) _resolvePalette(
    PaperColors colors,
    Brightness brightness,
  ) {
    final isLight = brightness == Brightness.light;
    switch (label.trim().toLowerCase()) {
      case 'work':
        return (
          bg: isLight ? const Color(0xFFE5DFFF) : const Color(0xFF39334F),
          fg: isLight ? const Color(0xFF3D3275) : const Color(0xFFDDD6FF),
        );
      case 'personal':
        return (
          bg: isLight ? const Color(0xFFD9EFE1) : const Color(0xFF23392D),
          fg: isLight ? const Color(0xFF215436) : const Color(0xFFAEE6C1),
        );
      case 'ideas':
        return (
          bg: isLight ? const Color(0xFFFBE7CE) : const Color(0xFF3D2F22),
          fg: isLight ? const Color(0xFF6A4113) : const Color(0xFFF4CA9A),
        );
      case 'study':
        return (
          bg: isLight ? const Color(0xFFDCEAFB) : const Color(0xFF233346),
          fg: isLight ? const Color(0xFF22496F) : const Color(0xFFB6D7FA),
        );
      case 'journal':
      case 'health':
        return (
          bg: isLight ? const Color(0xFFF6DFE4) : const Color(0xFF3B272D),
          fg: isLight ? const Color(0xFF6D2835) : const Color(0xFFF2BAC3),
        );
      default:
        return (
          bg: highlighted ? colors.primarySoft : colors.paperSecondary,
          fg: highlighted ? colors.primaryText : colors.textSecondary,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final brightness = Theme.of(context).brightness;
    final palette = _resolvePalette(colors, brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: PaperTypography.metadata(palette.fg).copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
