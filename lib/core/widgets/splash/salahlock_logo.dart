import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_durations.dart';
import 'package:nimazapp/core/widgets/animations/scale_animation.dart';

/// App brand mark — uses `assets/images/salah_lock_icon.png`.
class SalahLockLogo extends StatelessWidget {
  const SalahLockLogo({
    super.key,
    this.size = 88,
    this.animate = true,
  });

  static const String assetPath = 'assets/images/salah_lock_icon.png';

  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    if (animate) {
      return ScaleAnimation(
        duration: AppDurations.slow,
        begin: 0.7,
        curve: Curves.easeOutBack,
        child: logo,
      );
    }
    return logo;
  }
}
