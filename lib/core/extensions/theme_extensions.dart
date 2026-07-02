import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_shadows.dart';
import 'package:nimazapp/core/theme/app_theme_extension.dart';

extension SalahLockThemeExtensionX on SalahLockThemeExtension {
  List<BoxShadow> get softShadow => AppShadows.soft(isDark: isDark);
  List<BoxShadow> get cardShadow => AppShadows.card(isDark: isDark);
  List<BoxShadow> get elevatedShadow => AppShadows.elevated(isDark: isDark);
}

extension ThemeDataX on ThemeData {
  SalahLockThemeExtension get sl =>
      extension<SalahLockThemeExtension>() ?? SalahLockThemeExtension.light;
}
