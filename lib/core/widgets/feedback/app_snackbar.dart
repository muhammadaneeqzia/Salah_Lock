import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

enum AppSnackBarType { info, success, warning, error }

abstract final class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final colors = _colorsFor(context, type);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_iconFor(type), color: colors.foreground, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.body(color: colors.foreground),
              ),
            ),
          ],
        ),
        backgroundColor: colors.background,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumRadius),
        margin: const EdgeInsets.all(AppSpacing.md),
        duration: duration,
        action: action,
      ),
    );
  }

  static ({Color background, Color foreground}) _colorsFor(
    BuildContext context,
    AppSnackBarType type,
  ) {
    final scheme = context.colors;
    return switch (type) {
      AppSnackBarType.info => (
          background: scheme.inverseSurface,
          foreground: scheme.onInverseSurface,
        ),
      AppSnackBarType.success => (
          background: context.slTheme.prayerCompleted,
          foreground: Colors.white,
        ),
      AppSnackBarType.warning => (
          background: scheme.secondary,
          foreground: scheme.onSecondary,
        ),
      AppSnackBarType.error => (
          background: scheme.error,
          foreground: scheme.onError,
        ),
    };
  }

  static IconData _iconFor(AppSnackBarType type) => switch (type) {
        AppSnackBarType.info => Icons.info_outline,
        AppSnackBarType.success => Icons.check_circle_outline,
        AppSnackBarType.warning => Icons.warning_amber_outlined,
        AppSnackBarType.error => Icons.error_outline,
      };
}
