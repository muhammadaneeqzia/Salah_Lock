import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/qibla/kaaba_illustration.dart';
import 'package:nimazapp/features/qibla/utils/qibla_calculator.dart';

/// Premium live Qibla compass with smooth rotation.
class QiblaCompassDial extends StatefulWidget {
  const QiblaCompassDial({
    super.key,
    required this.qiblaRotationDegrees,
    required this.heading,
    required this.qiblaBearing,
    required this.isAligned,
    this.size = 300,
    this.isStaticMode = false,
  });

  final double? qiblaRotationDegrees;
  final double? heading;
  final double qiblaBearing;
  final bool isAligned;
  final double size;
  final bool isStaticMode;

  @override
  State<QiblaCompassDial> createState() => _QiblaCompassDialState();
}

class _QiblaCompassDialState extends State<QiblaCompassDial>
    with SingleTickerProviderStateMixin {
  double _displayHeading = 0;
  double _displayQiblaRot = 0;
  bool _initialized = false;

  @override
  void didUpdateWidget(QiblaCompassDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAngles();
  }

  @override
  void initState() {
    super.initState();
    _syncAngles();
  }

  void _syncAngles() {
    final h = widget.heading ?? 0;
    final q = widget.qiblaRotationDegrees ?? 0;

    if (!_initialized) {
      _displayHeading = h;
      _displayQiblaRot = q;
      _initialized = true;
      return;
    }

    setState(() {
      _displayHeading = lerpAngleDegrees(_displayHeading, h, 0.22);
      _displayQiblaRot = lerpAngleDegrees(_displayQiblaRot, q, 0.22);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final size = widget.size;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer decorative ring (fixed)
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  sl.cardBackground,
                  sl.cardBackground.withValues(alpha: 0.92),
                  AppColors.primary.withValues(alpha: 0.08),
                ],
              ),
              border: Border.all(
                color: widget.isAligned
                    ? AppColors.success
                    : AppColors.primary.withValues(alpha: 0.5),
                width: widget.isAligned ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.isAligned ? AppColors.success : AppColors.primary)
                      .withValues(alpha: 0.25),
                  blurRadius: widget.isAligned ? 32 : 16,
                  spreadRadius: widget.isAligned ? 2 : 0,
                ),
              ],
            ),
          ),
          // Rotating compass rose (skipped in static — North fixed at top)
          Transform.rotate(
            angle: widget.isStaticMode
                ? 0
                : -_displayHeading * math.pi / 180,
            child: CustomPaint(
              size: Size(size * 0.88, size * 0.88),
              painter: _CompassRosePainter(
                isAligned: widget.isAligned,
                qiblaBearing: widget.qiblaBearing,
                isStaticMode: widget.isStaticMode,
              ),
            ),
          ),
          // Qibla needle + Kaaba (rotates relative to phone top)
          Transform.rotate(
            angle: _displayQiblaRot * math.pi / 180,
            child: SizedBox(
              width: size * 0.75,
              height: size * 0.75,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  // Gold needle line
                  Positioned(
                    top: size * 0.08,
                    child: Container(
                      width: 5,
                      height: size * 0.34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFFD54F),
                            Color(0xFF006075),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: KaabaIllustration(
                      size: size * 0.22,
                      glow: widget.isAligned,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Center hub
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: sl.primaryGradient,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 6,
                ),
              ],
            ),
            child: const Icon(Icons.explore, color: Colors.white, size: 12),
          ),
          Positioned(
            top: 10,
            child: Column(
              children: [
                Icon(
                  Icons.arrow_drop_up,
                  color: widget.isAligned
                      ? AppColors.success
                      : AppColors.primary,
                  size: 28,
                ),
                Text(
                  widget.isStaticMode ? 'NORTH' : 'PHONE',
                  style: AppTextStyles.caption(color: AppColors.primary).copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassRosePainter extends CustomPainter {
  _CompassRosePainter({
    required this.isAligned,
    required this.qiblaBearing,
    required this.isStaticMode,
  });

  final bool isAligned;
  final double qiblaBearing;
  final bool isStaticMode;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Inner fill
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.background,
            AppColors.accentSoft.withValues(alpha: 0.4),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.primary.withValues(alpha: 0.35);
    canvas.drawCircle(center, radius - 8, ringPaint);

    // Degree ticks
    for (var i = 0; i < 360; i += 5) {
      final angle = i * math.pi / 180;
      final isMajor = i % 30 == 0;
      final isCardinal = i % 90 == 0;
      final len = isCardinal ? 16.0 : (isMajor ? 11.0 : 5.0);
      final outer = radius - 10;
      final inner = outer - len;

      final p1 = Offset(
        center.dx + outer * math.sin(angle),
        center.dy - outer * math.cos(angle),
      );
      final p2 = Offset(
        center.dx + inner * math.sin(angle),
        center.dy - inner * math.cos(angle),
      );

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeWidth = isCardinal ? 2.5 : (isMajor ? 1.5 : 0.8)
          ..color = isCardinal
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: isMajor ? 0.5 : 0.25),
      );
    }

    // Qibla arc highlight on rose
    final qiblaRad = qiblaBearing * math.pi / 180;
    final arcRect = Rect.fromCircle(center: center, radius: radius - 20);
    canvas.drawArc(
      arcRect,
      -math.pi / 2 + qiblaRad - 0.12,
      0.24,
      false,
      Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.85)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    const cardinals = ['N', 'E', 'S', 'W'];
    for (var i = 0; i < 4; i++) {
      final angle = i * 90 * math.pi / 180;
      final labelRadius = radius - 36;
      final pos = Offset(
        center.dx + labelRadius * math.sin(angle),
        center.dy - labelRadius * math.cos(angle),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: cardinals[i],
          style: TextStyle(
            fontSize: i == 0 ? 17 : 14,
            fontWeight: FontWeight.w800,
            color: i == 0 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CompassRosePainter oldDelegate) =>
      oldDelegate.isAligned != isAligned ||
      oldDelegate.qiblaBearing != qiblaBearing ||
      oldDelegate.isStaticMode != isStaticMode;
}
