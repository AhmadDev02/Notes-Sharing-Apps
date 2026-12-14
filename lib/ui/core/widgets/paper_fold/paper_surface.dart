import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';

/// Reusable paper sheet surface supporting optional subtle notebook ruled lines.
class PaperSurface extends StatelessWidget {
  const PaperSurface({
    super.key,
    required this.child,
    this.color,
    this.borderRadius = 18.0,
    this.padding = const EdgeInsets.all(16),
    this.showShadow = true,
    this.showRuledLines = false,
    this.lineSpacing = 32.0,
  });

  final Widget child;
  final Color? color;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool showShadow;
  final bool showRuledLines;
  final double lineSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final resolvedColor = color ?? colors.paperSurface;

    return Container(
      decoration: BoxDecoration(
        color: resolvedColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: colors.border),
        boxShadow: showShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.paperShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: showRuledLines
            ? _RuledPaperPainter(
                lineColor: colors.ruledLine,
                marginLineColor: colors.danger.withValues(alpha: 0.25),
                lineSpacing: lineSpacing,
              )
            : null,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

class _RuledPaperPainter extends CustomPainter {
  const _RuledPaperPainter({
    required this.lineColor,
    required this.marginLineColor,
    required this.lineSpacing,
  });

  final Color lineColor;
  final Color marginLineColor;
  final double lineSpacing;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    for (double y = lineSpacing; y < size.height; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final marginPaint = Paint()
      ..color = marginLineColor
      ..strokeWidth = 1.0;
    const marginX = 28.0;
    if (size.width > marginX * 2) {
      canvas.drawLine(
        const Offset(marginX, 0),
        Offset(marginX, size.height),
        marginPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RuledPaperPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.marginLineColor != marginLineColor ||
        oldDelegate.lineSpacing != lineSpacing;
  }
}
