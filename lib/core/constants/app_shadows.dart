import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

/// Elevation and shadow tokens.
abstract final class AppShadows {
  static List<BoxShadow> soft({bool isDark = false}) => [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.25)
              : AppColors.primary.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> card({bool isDark = false}) => [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.35)
              : AppColors.textPrimary.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> elevated({bool isDark = false}) => [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.45)
              : AppColors.textPrimary.withValues(alpha: 0.12),
          blurRadius: 32,
          offset: const Offset(0, 12),
          spreadRadius: -8,
        ),
      ];

  static List<BoxShadow> glow({Color? color, bool isDark = false}) => [
        BoxShadow(
          color: (color ?? AppColors.primary).withValues(
            alpha: isDark ? 0.35 : 0.25,
          ),
          blurRadius: 24,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ];
}
