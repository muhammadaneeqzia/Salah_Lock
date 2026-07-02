import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_durations.dart';

/// Soft pulsing glow for active prayer state.
class PrayerGlowIndicator extends StatefulWidget {
  const PrayerGlowIndicator({
    super.key,
    this.size = 12,
    this.color,
    this.active = true,
  });

  final double size;
  final Color? color;
  final bool active;

  @override
  State<PrayerGlowIndicator> createState() => _PrayerGlowIndicatorState();
}

class _PrayerGlowIndicatorState extends State<PrayerGlowIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.active) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(PrayerGlowIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.prayerActive;
    if (!widget.active) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.4)),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1 + _controller.value * 0.6;
        return Container(
          width: widget.size * scale,
          height: widget.size * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35 + _controller.value * 0.25),
                blurRadius: 8 + _controller.value * 6,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Wrapper card with gentle glow border for active prayer.
class ActivePrayerGlowCard extends StatelessWidget {
  const ActivePrayerGlowCard({
    super.key,
    required this.child,
    this.isActive = false,
  });

  final Widget child;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    if (!isActive) return child;
    return AnimatedContainer(
      duration: AppDurations.normal,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 24,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}
