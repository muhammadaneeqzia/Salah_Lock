import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

/// Subtle 8-point star tessellation watermark (reference UI).
class IslamicGeometricPattern extends StatelessWidget {
  const IslamicGeometricPattern({
    super.key,
    this.opacity,
    this.child,
  });

  final double? opacity;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final patternOpacity = opacity ?? (isDark ? 0.04 : 0.06);

    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _GeometricPatternPainter(
            color: context.colors.primary.withValues(alpha: patternOpacity),
          ),
        ),
        if (child != null) child!,
      ],
    );
  }
}

class _GeometricPatternPainter extends CustomPainter {
  _GeometricPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 72.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var y = -cell; y < size.height + cell; y += cell) {
      for (var x = -cell; x < size.width + cell; x += cell) {
        _drawStar(canvas, Offset(x + cell / 2, y + cell / 2), cell * 0.38, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    const points = 8;
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius * 0.42;
      final angle = (math.pi / points) * i - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GeometricPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
