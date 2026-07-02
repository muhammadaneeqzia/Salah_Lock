import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

/// Subtle drifting gradient for splash and hero sections.
class AnimatedGradientBackground extends StatefulWidget {
  const AnimatedGradientBackground({
    super.key,
    required this.child,
    this.colors,
    this.stops,
  });

  final Widget child;
  final List<Color>? colors;
  final List<double>? stops;

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ??
        const [
          Color(0xFF0A0E12),
          Color(0xFF121A22),
          Color(0xFF0F1814),
          Color(0xFF0A0E12),
        ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + _controller.value * 0.4, -1),
              end: Alignment(1 - _controller.value * 0.3, 1),
              colors: colors,
              stops: widget.stops ?? const [0.0, 0.35, 0.7, 1.0],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Soft ambient orbs for depth without clutter.
class AmbientGlowLayer extends StatelessWidget {
  const AmbientGlowLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -40,
          child: _orb(AppColors.accent.withValues(alpha: 0.12), 200),
        ),
        Positioned(
          bottom: 120,
          left: -60,
          child: _orb(AppColors.secondary.withValues(alpha: 0.08), 160),
        ),
        Positioned(
          top: MediaQuery.sizeOf(context).height * 0.35,
          left: MediaQuery.sizeOf(context).width * 0.3,
          child: _orb(AppColors.primary.withValues(alpha: 0.1), 120),
        ),
      ],
    );
  }

  Widget _orb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 80, spreadRadius: 20),
        ],
      ),
    );
  }
}
