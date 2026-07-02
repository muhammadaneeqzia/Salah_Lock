import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

/// Banner when live compass is unavailable (e.g. web / no sensor).
class QiblaStaticHint extends StatelessWidget {
  const QiblaStaticHint({
    super.key,
    required this.bearing,
    required this.cardinal,
    this.isWeb = false,
  });

  final double bearing;
  final String cardinal;
  final bool isWeb;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.12),
        borderRadius: AppRadius.mediumRadius,
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.explore, color: context.iconAccent, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Qibla direction: ${bearing.toStringAsFixed(1)}° $cardinal',
                  style: AppTextStyles.bodyMedium(isDark: sl.isDark).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isWeb
                      ? 'Arrow on the dial shows Qibla from North. For live compass, use the Android app.'
                      : 'Rotate yourself until the Kaaba icon points to PHONE ↑',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
