import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

enum IllustrationTone { calm, focus, trust, growth }

class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({
    super.key,
    this.icon = Icons.spa_outlined,
    this.tone = IllustrationTone.calm,
    this.height = 220,
  });

  final IconData icon;
  final IllustrationTone tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final accent = _accentFor(tone, context);

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.12),
            sl.cardBackground,
          ],
        ),
        border: Border.all(color: sl.borderColor.withValues(alpha: 0.5)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 24,
            right: 32,
            child: Icon(
              Icons.circle,
              size: 48,
              color: accent.withValues(alpha: 0.08),
            ),
          ),
          Icon(icon, size: 72, color: accent.withValues(alpha: 0.55)),
        ],
      ),
    );
  }

  Color _accentFor(IllustrationTone tone, BuildContext context) {
    return switch (tone) {
      IllustrationTone.calm => context.iconAccent,
      IllustrationTone.focus => context.iconAccent,
      IllustrationTone.trust => context.slTheme.isDark
          ? AppColors.accent
          : AppColors.secondary,
      IllustrationTone.growth => context.iconAccent,
    };
  }
}
