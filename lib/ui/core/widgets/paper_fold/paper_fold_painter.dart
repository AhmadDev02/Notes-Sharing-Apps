import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// CustomPainter rendering a realistic folded paper sheet with a dynamic
/// diagonal bottom-right fold, underside shading, crease highlight, and
/// elevation shadows that respond smoothly to [foldProgress].
class PaperFoldPainter extends CustomPainter {
  const PaperFoldPainter({
    required this.foldProgress,
    required this.surfaceColor,
    required this.foldColor,
    required this.foldBackColor,
    required this.borderColor,
    required this.shadowColor,
    required this.brightness,
    this.cornerRadius = 16.0,
    this.baseFoldSize = 20.0,
    this.maxExtraFold = 24.0,
    this.isFocused = false,
    this.focusColor,
  });

  final double foldProgress;
  final Color surfaceColor;
  final Color foldColor;
  final Color foldBackColor;
  final Color borderColor;
  final Color shadowColor;
  final Brightness brightness;
  final double cornerRadius;
  final double baseFoldSize;
  final double maxExtraFold;
  final bool isFocused;
  final Color? focusColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final w = size.width;
    final h = size.height;
    final r = math.min(cornerRadius, math.min(w, h) * 0.25);
    final maxPossibleFold = math.min(w, h) * 0.42;
    final foldSize = math.min(
      baseFoldSize + (maxExtraFold * foldProgress),
      maxPossibleFold,
    );

    // Subtle organic curve offset on the crease so the fold does not look stiff.
    final curveDepth = 2.5 + (4.5 * foldProgress);
    final creaseStart = Offset(w - foldSize, h);
    final creaseEnd = Offset(w, h - foldSize);
    final creaseControl = Offset(
      w - foldSize * 0.52 - curveDepth * 0.4,
      h - foldSize * 0.52 - curveDepth * 0.4,
    );

    // 1. Main paper sheet path with bottom-right diagonal cut.
    final sheetPath = Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, creaseEnd.dy)
      ..quadraticBezierTo(
        creaseControl.dx,
        creaseControl.dy,
        creaseStart.dx,
        creaseStart.dy,
      )
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    // 2. Soft paper drop shadow underneath the sheet.
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        7.0 + (4.0 * foldProgress),
      );
    canvas.save();
    canvas.translate(0, 3.0 + (2.0 * foldProgress));
    canvas.drawPath(sheetPath, shadowPaint);
    canvas.restore();

    // 3. Paper body with very gentle directional lighting gradient.
    final lightTopLeft = Color.lerp(
          surfaceColor,
          Colors.white,
          brightness == Brightness.light ? 0.25 : 0.04,
        ) ??
        surfaceColor;
    final warmBottomRight = Color.lerp(
          surfaceColor,
          foldColor,
          brightness == Brightness.light ? 0.06 : 0.08,
        ) ??
        surfaceColor;

    final sheetPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w, h),
        <Color>[lightTopLeft, surfaceColor, warmBottomRight],
        const <double>[0.0, 0.55, 1.0],
      );
    canvas.drawPath(sheetPath, sheetPaint);

    // Crisp outer paper border (or visible focus ring).
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isFocused ? 2.2 : 1.0
      ..color = isFocused ? (focusColor ?? borderColor) : borderColor;
    canvas.drawPath(sheetPath, strokePaint);

    // 4. Folded flap geometry (curved back-of-paper triangle).
    // As the corner lifts, the folded tip projects slightly inward/upward.
    final tipShift = 2.0 + (6.5 * foldProgress);
    final foldTip = Offset(
      w - foldSize + tipShift * 0.25,
      h - foldSize + tipShift * 0.25,
    );

    final flapPath = Path()
      ..moveTo(creaseStart.dx, creaseStart.dy)
      ..quadraticBezierTo(
        creaseControl.dx,
        creaseControl.dy,
        creaseEnd.dx,
        creaseEnd.dy,
      )
      ..quadraticBezierTo(
        w - foldSize * 0.85,
        h - foldSize * 0.15,
        foldTip.dx,
        foldTip.dy,
      )
      ..quadraticBezierTo(
        w - foldSize * 0.15,
        h - foldSize * 0.85,
        creaseStart.dx,
        creaseStart.dy,
      );

    // Build exact closed triangle flap from crease to lifted apex.
    final cleanFlapPath = Path()
      ..moveTo(creaseStart.dx, creaseStart.dy)
      ..quadraticBezierTo(
        creaseControl.dx,
        creaseControl.dy,
        creaseEnd.dx,
        creaseEnd.dy,
      )
      ..lineTo(foldTip.dx, foldTip.dy)
      ..close();

    // Remove unused intermediate path reference.
    flapPath.reset();

    // 5. Shadow cast by the lifted corner onto the paper surface above/left of it.
    final castOffset = 2.5 + (6.0 * foldProgress);
    final castShadowPath = cleanFlapPath.shift(
      Offset(-castOffset * 0.65, -castOffset * 0.55),
    );
    canvas.save();
    canvas.clipPath(sheetPath);
    final castShadowPaint = Paint()
      ..shader = ui.Gradient.radial(
        foldTip,
        foldSize * 1.15,
        <Color>[
          shadowColor.withValues(alpha: (0.28 + 0.22 * foldProgress)),
          shadowColor.withValues(alpha: 0.0),
        ],
      )
      ..maskFilter = ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        4.0 + (4.0 * foldProgress),
      );
    canvas.drawPath(castShadowPath, castShadowPaint);
    canvas.restore();

    // 6. Draw the folded paper flap (underside) with lighting gradient.
    final flapHighlight = Color.lerp(
          foldColor,
          Colors.white,
          brightness == Brightness.light ? 0.18 : 0.09,
        ) ??
        foldColor;
    final flapGradient = Paint()
      ..shader = ui.Gradient.linear(
        foldTip,
        Offset(
          (creaseStart.dx + creaseEnd.dx) * 0.5,
          (creaseStart.dy + creaseEnd.dy) * 0.5,
        ),
        <Color>[foldBackColor, foldColor, flapHighlight],
        const <double>[0.0, 0.65, 1.0],
      );
    canvas.drawPath(cleanFlapPath, flapGradient);

    // Subtle crease border & ridge specular line.
    final flapBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = borderColor.withValues(alpha: 0.85);
    canvas.drawPath(cleanFlapPath, flapBorderPaint);

    final creaseHighlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = (brightness == Brightness.light ? Colors.white : Colors.white70)
          .withValues(alpha: brightness == Brightness.light ? 0.45 : 0.14);
    final creaseLine = Path()
      ..moveTo(creaseStart.dx, creaseStart.dy)
      ..quadraticBezierTo(
        creaseControl.dx,
        creaseControl.dy,
        creaseEnd.dx,
        creaseEnd.dy,
      );
    canvas.drawPath(creaseLine, creaseHighlightPaint);
  }

  @override
  bool shouldRepaint(covariant PaperFoldPainter oldDelegate) {
    return oldDelegate.foldProgress != foldProgress ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.foldColor != foldColor ||
        oldDelegate.foldBackColor != foldBackColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.brightness != brightness ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.baseFoldSize != baseFoldSize ||
        oldDelegate.maxExtraFold != maxExtraFold ||
        oldDelegate.isFocused != isFocused ||
        oldDelegate.focusColor != focusColor;
  }
}
