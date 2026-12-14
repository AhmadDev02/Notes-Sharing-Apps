import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';

/// Pill-shaped lavender filter chip matching the digital stationery aesthetic.
class FilterChipWidget extends StatelessWidget {
  const FilterChipWidget({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconFill = 0.0,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final double iconFill;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final bgColor = selected ? colors.primaryAction : colors.paperSurface;
    final fgColor = selected ? colors.onPrimaryAction : colors.textPrimary;
    final borderColor = selected ? colors.primaryAction : colors.border;

    return Semantics(
      button: true,
      selected: selected,
      label: count != null ? '$label ($count)' : label,
      child: Material(
        color: bgColor,
        elevation: selected ? 2 : 0,
        shadowColor: colors.paperShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(color: borderColor),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 16, fill: iconFill, color: fgColor),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    style: PaperTypography.caption(fgColor).copyWith(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
