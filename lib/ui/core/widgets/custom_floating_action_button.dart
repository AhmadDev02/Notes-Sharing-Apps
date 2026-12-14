import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_decorations.dart';

/// Circular lavender Floating Action Button with subtle ink accent rays.
class CustomFloatingActionButton extends StatelessWidget {
  const CustomFloatingActionButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Create new note',
    this.icon,
  });

  final VoidCallback onPressed;
  final String tooltip;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          right: -6,
          top: -8,
          child: IgnorePointer(
            child: SizedBox(
              width: 22,
              height: 18,
              child: CustomPaint(
                painter: HandDrawnRaysPainter(color: colors.primaryText),
              ),
            ),
          ),
        ),
        FloatingActionButton(
          onPressed: onPressed,
          tooltip: tooltip,
          backgroundColor: colors.primaryAction,
          foregroundColor: colors.onPrimaryAction,
          elevation: 4,
          highlightElevation: 6,
          shape: const CircleBorder(),
          child: Icon(icon ?? Symbols.add_rounded, size: 30),
        ),
      ],
    );
  }
}
