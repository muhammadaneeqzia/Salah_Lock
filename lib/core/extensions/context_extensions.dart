import 'package:flutter/material.dart';
import 'package:nimazapp/core/theme/app_theme_extension.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  bool get isDarkMode => theme.brightness == Brightness.dark;

  SalahLockThemeExtension get slTheme =>
      theme.extension<SalahLockThemeExtension>() ??
      (isDarkMode ? SalahLockThemeExtension.dark : SalahLockThemeExtension.light);

  /// Theme-aware icon colors (use instead of [colors.primary] for icons in dark mode).
  Color get iconAccent => slTheme.iconAccent;
  Color get iconMuted => slTheme.iconMuted;
  Color get iconOnPrimary => slTheme.iconOnPrimary;

  void showAppSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? theme.colorScheme.error : null,
      ),
    );
  }
}
