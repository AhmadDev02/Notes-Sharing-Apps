import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Paints the signature top-right curled page peel behind the Home header,
/// revealing a soft lavender backing sheet underneath.
class TopRightPagePeelPainter extends CustomPainter {
  const TopRightPagePeelPainter({
    required this.paperColor,
    required this.foldColor,
    required this.underlayColor,
    required this.shadowColor,
    required this.brightness,
  });

  final Color paperColor;
  final Color foldColor;
  final Color underlayColor;
  final Color shadowColor;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final w = size.width;
    final peelWidth = math.min(w * 0.44, 195.0);
    final peelHeight = math.min(size.height * 0.92, 165.0);

    final startX = w - peelWidth;
    final endY = peelHeight;

    final underlayPath = Path()
      ..moveTo(startX, 0)
      ..lineTo(w, 0)
      ..lineTo(w, endY)
      ..quadraticBezierTo(
        w - peelWidth * 0.34,
        endY * 0.62,
        startX,
        0,
      )
      ..close();

    final underlayPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(startX, 0),
        Offset(w, endY * 0.6),
        <Color>[
          underlayColor.withValues(
            alpha: brightness == Brightness.light ? 0.65 : 0.85,
          ),
          underlayColor,
        ],
      );
    canvas.drawPath(underlayPath, underlayPaint);

    final flapTip = Offset(w - peelWidth * 0.42, endY * 0.68);
    final flapPath = Path()
      ..moveTo(startX, 0)
      ..quadraticBezierTo(
        startX + peelWidth * 0.16,
        endY * 0.56,
        flapTip.dx,
        flapTip.dy,
      )
      ..quadraticBezierTo(
        w - peelWidth * 0.18,
        endY * 0.86,
        w,
        endY,
      )
      ..quadraticBezierTo(
        w - peelWidth * 0.46,
        endY * 0.48,
        startX,
        0,
      )
      ..close();

    final shadowPaint = Paint()
      ..color = shadowColor.withValues(
        alpha: brightness == Brightness.light ? 0.28 : 0.55,
      )
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 12);
    canvas.save();
    canvas.translate(5, 6);
    canvas.drawPath(flapPath, shadowPaint);
    canvas.restore();

    final flapGradient = Paint()
      ..shader = ui.Gradient.linear(
        Offset(startX + peelWidth * 0.1, endY * 0.15),
        Offset(w - peelWidth * 0.15, endY * 0.75),
        <Color>[
          Color.lerp(
            paperColor,
            Colors.white,
            brightness == Brightness.light ? 0.35 : 0.08,
          )!,
          paperColor,
          foldColor,
        ],
        const <double>[0.0, 0.55, 1.0],
      );
    canvas.drawPath(flapPath, flapGradient);
  }

  @override
  bool shouldRepaint(covariant TopRightPagePeelPainter oldDelegate) {
    return oldDelegate.paperColor != paperColor ||
        oldDelegate.foldColor != foldColor ||
        oldDelegate.underlayColor != underlayColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.brightness != brightness;
  }
}

/// Paints three tiny hand-drawn ink accent rays above a heading or FAB.
class HandDrawnRaysPainter extends CustomPainter {
  const HandDrawnRaysPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.15, size.height * 0.65),
      Offset(size.width * 0.05, size.height * 0.30),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.48, size.height * 0.48),
      Offset(size.width * 0.52, size.height * 0.08),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.80, size.height * 0.72),
      Offset(size.width * 0.96, size.height * 0.48),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant HandDrawnRaysPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Paints a soft hand-drawn lavender marker underline beneath the subtitle.
class HandDrawnUnderlinePainter extends CustomPainter {
  const HandDrawnUnderlinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(2, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.15,
        size.width - 2,
        size.height * 0.48,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HandDrawnUnderlinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
