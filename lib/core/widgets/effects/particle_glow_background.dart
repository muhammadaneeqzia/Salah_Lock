import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

/// Tiny floating particles with soft glow — peaceful, not flashy.
class ParticleGlowBackground extends StatefulWidget {
  const ParticleGlowBackground({
    super.key,
    this.particleCount = 18,
    this.child,
  });

  final int particleCount;
  final Widget? child;

  @override
  State<ParticleGlowBackground> createState() => _ParticleGlowBackgroundState();
}

class _ParticleGlowBackgroundState extends State<ParticleGlowBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;
  final _random = math.Random(42);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _particles = List.generate(widget.particleCount, (_) => _Particle.random(_random));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _ParticlePainter(
                particles: _particles,
                progress: _controller.value,
              ),
            );
          },
        ),
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });

  factory _Particle.random(math.Random r) {
    return _Particle(
      x: r.nextDouble(),
      y: r.nextDouble(),
      size: 1.5 + r.nextDouble() * 2.5,
      speed: 0.2 + r.nextDouble() * 0.5,
      opacity: 0.15 + r.nextDouble() * 0.35,
    );
  }

  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.particles, required this.progress});

  final List<_Particle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dy = ((p.y + progress * p.speed) % 1.0) * size.height;
      final paint = Paint()
        ..color = AppColors.secondary.withValues(alpha: p.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(
        Offset(p.x * size.width, dy),
        p.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
