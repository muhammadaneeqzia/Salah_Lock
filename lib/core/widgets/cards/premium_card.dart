import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';
import 'package:nimazapp/core/widgets/animations/fade_animation.dart';

class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.gradient,
    this.animateIn = false,
    this.delay = Duration.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final bool animateIn;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? sl.cardBackground : null,
        borderRadius: AppRadius.largeRadius,
        border: Border.all(color: sl.borderColor.withValues(alpha: 0.65)),
        boxShadow: sl.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.largeRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.largeRadius,
          splashColor: context.colors.primary.withValues(alpha: 0.06),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
            child: child,
          ),
        ),
      ),
    );

    if (animateIn) {
      card = FadeAnimation(delay: delay, child: card);
    }
    return card;
  }
}
