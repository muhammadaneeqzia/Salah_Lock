import 'package:flutter/material.dart';

/// SalahLock — premium deep-teal palette (Salah Step inspired).
abstract final class AppColors {
  // Brand teal
  static const Color primary = Color(0xFF006075);
  static const Color primaryLight = Color(0xFF007A92);
  static const Color primaryDark = Color(0xFF004D61);
  static const Color primaryDeep = Color(0xFF003848);

  // Accent — soft cyan highlight (not gold)
  static const Color secondary = Color(0xFF4DA8BC);
  static const Color secondaryLight = Color(0xFF7EC8D8);
  static const Color accent = Color(0xFF5EB5C9);
  static const Color accentSoft = Color(0xFFD4E8EE);

  // Light surfaces
  static const Color background = Color(0xFFF5F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color patternTint = Color(0xFF006075);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0A1A1E);
  static const Color darkSurface = Color(0xFF122830);
  static const Color cardBackgroundDark = Color(0xFF145A6E);
  static const Color darkCardElevated = Color(0xFF1A6B80);

  // Text
  static const Color textPrimary = Color(0xFF0D2A33);
  static const Color textSecondary = Color(0xFF5A7A85);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textPrimaryDark = Color(0xFFF0F7F9);
  static const Color textSecondaryDark = Color(0xFF8BA8B3);

  // Semantic
  static const Color success = Color(0xFF2A8F7A);
  static const Color warning = Color(0xFFD4A017);
  static const Color error = Color(0xFFC45C4A);

  // Prayer states
  static const Color prayerActive = Color(0xFF006075);
  static const Color prayerPending = Color(0xFF8BA8B3);
  static const Color prayerCompleted = Color(0xFF2A8F7A);
  static const Color prayerMissed = Color(0xFFB85C50);

  // Utility
  static const Color overlayDark = Color(0x990A1A1E);
  static const Color shimmer = Color(0xFFE8F0F2);
  static const Color shimmerDark = Color(0xFF1E3A44);
  static const Color border = Color(0xFFD8E6EA);
  static const Color borderDark = Color(0xFF2A4550);
  static const Color transparent = Colors.transparent;
  static const Color glassLight = Color(0xCCFFFFFF);
  static const Color glassDark = Color(0xCC122830);

  // Light gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF007A92), Color(0xFF004D61)],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF007A92), Color(0xFF004D61)],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4DA8BC), Color(0xFF7EC8D8)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF5F9FA), Color(0xFFEEF4F6)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF007A92), Color(0xFF004D61)],
  );

  static const LinearGradient lockScreenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF004D61), Color(0xFF006075), Color(0xFF0A1A1E)],
    stops: [0.0, 0.45, 1.0],
  );

  // Dark gradients
  static const LinearGradient darkBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A1A1E), Color(0xFF0F2228)],
  );

  static const LinearGradient darkPrimaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A6B80), Color(0xFF004D61)],
  );

  static const LinearGradient darkLockScreenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A1A1E), Color(0xFF004D61), Color(0xFF0A1A1E)],
    stops: [0.0, 0.4, 1.0],
  );

  static const LinearGradient prayerActiveGradient = LinearGradient(
    colors: [Color(0xFF007A92), Color(0xFF004D61)],
  );

  static const LinearGradient prayerCompletedGradient = LinearGradient(
    colors: [Color(0xFF2A8F7A), Color(0xFF3AAB94)],
  );

  static const LinearGradient prayerPendingGradient = LinearGradient(
    colors: [Color(0xFF6B8A94), Color(0xFF8BA8B3)],
  );
}
