import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

/// Extended theme tokens beyond Material [ThemeData].
@immutable
class SalahLockThemeExtension extends ThemeExtension<SalahLockThemeExtension> {
  const SalahLockThemeExtension({
    required this.isDark,
    required this.backgroundGradient,
    required this.primaryGradient,
    required this.lockScreenGradient,
    required this.cardBackground,
    required this.glassColor,
    required this.borderColor,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.textSecondary,
    required this.prayerActive,
    required this.prayerCompleted,
    required this.prayerPending,
    required this.iconAccent,
    required this.iconMuted,
    required this.iconOnPrimary,
  });

  final bool isDark;
  final LinearGradient backgroundGradient;
  final LinearGradient primaryGradient;
  final LinearGradient lockScreenGradient;
  final Color cardBackground;
  final Color glassColor;
  final Color borderColor;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Color textSecondary;
  final Color prayerActive;
  final Color prayerCompleted;
  final Color prayerPending;
  /// Decorative / input / list icons.
  final Color iconAccent;
  /// Chevrons, hints, inactive icons.
  final Color iconMuted;
  /// Icons on teal buttons & headers.
  final Color iconOnPrimary;

  static SalahLockThemeExtension light = const SalahLockThemeExtension(
    isDark: false,
    backgroundGradient: AppColors.backgroundGradient,
    primaryGradient: AppColors.primaryGradient,
    lockScreenGradient: AppColors.lockScreenGradient,
    cardBackground: AppColors.cardBackground,
    glassColor: AppColors.glassLight,
    borderColor: AppColors.border,
    shimmerBase: AppColors.shimmer,
    shimmerHighlight: Color(0xFFE8F0F2),
    textSecondary: AppColors.textSecondary,
    prayerActive: AppColors.prayerActive,
    prayerCompleted: AppColors.prayerCompleted,
    prayerPending: AppColors.prayerPending,
    iconAccent: AppColors.primary,
    iconMuted: AppColors.textSecondary,
    iconOnPrimary: AppColors.textOnPrimary,
  );

  static SalahLockThemeExtension dark = const SalahLockThemeExtension(
    isDark: true,
    backgroundGradient: AppColors.darkBackgroundGradient,
    primaryGradient: AppColors.darkPrimaryGradient,
    lockScreenGradient: AppColors.darkLockScreenGradient,
    cardBackground: AppColors.cardBackgroundDark,
    glassColor: AppColors.glassDark,
    borderColor: AppColors.borderDark,
    shimmerBase: AppColors.shimmerDark,
    shimmerHighlight: Color(0xFF1E3A44),
    textSecondary: AppColors.textSecondaryDark,
    prayerActive: AppColors.primaryLight,
    prayerCompleted: AppColors.prayerCompleted,
    prayerPending: AppColors.prayerPending,
    iconAccent: AppColors.secondaryLight,
    iconMuted: AppColors.textSecondaryDark,
    iconOnPrimary: AppColors.textOnPrimary,
  );

  @override
  SalahLockThemeExtension copyWith({
    bool? isDark,
    LinearGradient? backgroundGradient,
    LinearGradient? primaryGradient,
    LinearGradient? lockScreenGradient,
    Color? cardBackground,
    Color? glassColor,
    Color? borderColor,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? textSecondary,
    Color? prayerActive,
    Color? prayerCompleted,
    Color? prayerPending,
    Color? iconAccent,
    Color? iconMuted,
    Color? iconOnPrimary,
  }) {
    return SalahLockThemeExtension(
      isDark: isDark ?? this.isDark,
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      lockScreenGradient: lockScreenGradient ?? this.lockScreenGradient,
      cardBackground: cardBackground ?? this.cardBackground,
      glassColor: glassColor ?? this.glassColor,
      borderColor: borderColor ?? this.borderColor,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      textSecondary: textSecondary ?? this.textSecondary,
      prayerActive: prayerActive ?? this.prayerActive,
      prayerCompleted: prayerCompleted ?? this.prayerCompleted,
      prayerPending: prayerPending ?? this.prayerPending,
      iconAccent: iconAccent ?? this.iconAccent,
      iconMuted: iconMuted ?? this.iconMuted,
      iconOnPrimary: iconOnPrimary ?? this.iconOnPrimary,
    );
  }

  @override
  SalahLockThemeExtension lerp(
    covariant ThemeExtension<SalahLockThemeExtension>? other,
    double t,
  ) {
    if (other is! SalahLockThemeExtension) return this;
    return t < 0.5 ? this : other;
  }
}
