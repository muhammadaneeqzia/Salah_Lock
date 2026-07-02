import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nimazapp/core/constants/app_colors.dart';

/// Typography system — Plus Jakarta Sans (UI) + Cormorant Garamond (spiritual display).
abstract final class AppTextStyles {
  static String get _uiFamily => GoogleFonts.plusJakartaSans().fontFamily!;
  static String get _displayFamily => GoogleFonts.cormorantGaramond().fontFamily!;

  static TextStyle displayLarge({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _displayFamily,
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.5,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
      );

  static TextStyle displayMedium({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _displayFamily,
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.25,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
      );

  static TextStyle headline({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _uiFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
      );

  static TextStyle title({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _uiFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
      );

  static TextStyle body({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _uiFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
      );

  static TextStyle bodyMedium({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _uiFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
      );

  static TextStyle caption({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _uiFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color ?? (isDark ? AppColors.textSecondaryDark : AppColors.textSecondary),
      );

  static TextStyle button({Color? color}) => TextStyle(
        fontFamily: _uiFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.2,
        color: color ?? Colors.white,
      );

  static TextStyle prayerTime({Color? color, bool isDark = false}) =>
      TextStyle(
        fontFamily: _uiFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.primary),
      );

  static TextStyle lockMessage({Color? color}) => TextStyle(
        fontFamily: _displayFamily,
        fontSize: 26,
        fontWeight: FontWeight.w500,
        height: 1.35,
        fontStyle: FontStyle.italic,
        color: color ?? AppColors.textPrimaryDark,
      );

  static TextStyle streakCount({Color? color}) => TextStyle(
        fontFamily: _uiFamily,
        fontSize: 36,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -1,
        color: color ?? AppColors.primary,
      );

  static TextTheme textTheme({required bool isDark}) => TextTheme(
        displayLarge: displayLarge(isDark: isDark),
        displayMedium: displayMedium(isDark: isDark),
        headlineMedium: headline(isDark: isDark),
        titleLarge: title(isDark: isDark),
        titleMedium: title(isDark: isDark).copyWith(fontSize: 16),
        bodyLarge: body(isDark: isDark),
        bodyMedium: bodyMedium(isDark: isDark),
        labelLarge: button(),
        bodySmall: caption(isDark: isDark),
        labelSmall: caption(isDark: isDark).copyWith(fontSize: 11),
      );
}
