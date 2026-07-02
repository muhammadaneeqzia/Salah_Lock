import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

/// Front-facing Kaaba (recognizable Kiswah + gold door & belt).
class KaabaIllustration extends StatelessWidget {
  const KaabaIllustration({
    super.key,
    this.size = 72,
    this.glow = false,
    this.showLabel = false,
  });

  final double size;
  final bool glow;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size * 1.2,
          child: CustomPaint(
            painter: _KaabaFrontPainter(glow: glow),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 4),
          Text(
            'الكعبة',
            style: TextStyle(
              fontSize: size * 0.16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ],
    );
  }
}

class _KaabaFrontPainter extends CustomPainter {
  _KaabaFrontPainter({required this.glow});

  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    if (glow) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, h * 0.58),
          width: w * 0.95,
          height: h * 0.35,
        ),
        Paint()
          ..color = const Color(0xFFFFD54F).withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
      );
    }

    // Marble base platform
    final baseRect = Rect.fromCenter(
      center: Offset(cx, h * 0.94),
      width: w * 0.92,
      height: h * 0.1,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(baseRect, const Radius.circular(4)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE8E4DC), Color(0xFFC9C4B8), Color(0xFFD8D4CC)],
        ).createShader(baseRect),
    );

    // Main cube body
    final bodyTop = h * 0.12;
    final bodyH = h * 0.78;
    final bodyW = w * 0.78;
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, bodyTop + bodyH / 2),
      width: bodyW,
      height: bodyH,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(3)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2A2A2A),
            const Color(0xFF0A0A0A),
            const Color(0xFF1E1E1E),
          ],
        ).createShader(bodyRect),
    );

    // Roof ledge (silver/grey trim)
    final roofRect = Rect.fromLTWH(
      bodyRect.left - 3,
      bodyRect.top - h * 0.04,
      bodyRect.width + 6,
      h * 0.05,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(roofRect, const Radius.circular(2)),
      Paint()..color = const Color(0xFF8A8A8A),
    );

    // Gold Kiswah belt (~2/3 height)
    final beltRect = Rect.fromLTWH(
      bodyRect.left + 5,
      bodyRect.top + bodyH * 0.38,
      bodyRect.width - 10,
      bodyH * 0.12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(beltRect, const Radius.circular(2)),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFB8860B),
            Color(0xFFFFD700),
            Color(0xFFFFF8E1),
            Color(0xFFFFD700),
            Color(0xFFB8860B),
          ],
          stops: [0, 0.25, 0.5, 0.75, 1],
        ).createShader(beltRect),
    );

    // Embroidery lines on belt
    final stitch = Paint()
      ..color = const Color(0xFF1A1A1A).withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final y = beltRect.top + beltRect.height * (0.2 + i * 0.15);
      canvas.drawLine(
        Offset(beltRect.left + 8, y),
        Offset(beltRect.right - 8, y),
        stitch,
      );
    }

    // Central gold door with arch
    final doorW = bodyW * 0.28;
    final doorH = bodyH * 0.32;
    final doorCenter = Offset(cx, bodyRect.bottom - doorH * 0.55);

    final doorPath = Path()
      ..moveTo(doorCenter.dx - doorW / 2, doorCenter.dy + doorH / 2)
      ..lineTo(doorCenter.dx - doorW / 2, doorCenter.dy - doorH * 0.2)
      ..quadraticBezierTo(
        doorCenter.dx,
        doorCenter.dy - doorH * 0.55,
        doorCenter.dx + doorW / 2,
        doorCenter.dy - doorH * 0.2,
      )
      ..lineTo(doorCenter.dx + doorW / 2, doorCenter.dy + doorH / 2)
      ..close();

    canvas.drawPath(
      doorPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF59D), Color(0xFFD4AF37), Color(0xFF8B6914)],
        ).createShader(doorPath.getBounds()),
    );

    // Door frame
    canvas.drawPath(
      doorPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFF8E1),
    );

    // Hajar al-Aswad dot (left side of door)
    canvas.drawCircle(
      Offset(doorCenter.dx - doorW * 0.55, doorCenter.dy + doorH * 0.1),
      doorW * 0.08,
      Paint()..color = const Color(0xFF1A1A1A),
    );
    canvas.drawCircle(
      Offset(doorCenter.dx - doorW * 0.55, doorCenter.dy + doorH * 0.1),
      doorW * 0.05,
      Paint()..color = const Color(0xFF4A4A4A),
    );

    // Corner gold filaments
    final corner = Paint()..color = const Color(0xFFD4AF37).withValues(alpha: 0.7);
    for (final dx in [bodyRect.left + 2, bodyRect.right - 4]) {
      canvas.drawRect(
        Rect.fromLTWH(dx, bodyRect.top + 8, 3, bodyH - 16),
        corner,
      );
    }

    // Subtle fabric texture on black area
    final texture = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 0.8;
    for (var i = 0; i < 8; i++) {
      final x = bodyRect.left + 12 + i * (bodyRect.width - 24) / 7;
      canvas.drawLine(
        Offset(x, bodyRect.top + 10),
        Offset(x, beltRect.top - 4),
        texture,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KaabaFrontPainter oldDelegate) =>
      oldDelegate.glow != glow;
}
