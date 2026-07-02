import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_shadows.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/widgets/primitives/app_pressable.dart';

/// Teal square prayer tile — matches reference grid cards.
class PrayerGridCard extends StatelessWidget {
  const PrayerGridCard({
    super.key,
    required this.label,
    required this.icon,
    this.timeLabel,
    this.onTap,
    this.isActive = false,
    this.isCompleted = false,
  });

  final String label;
  final IconData icon;
  final String? timeLabel;
  final VoidCallback? onTap;
  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark ? AppColors.darkPrimaryGradient : AppColors.cardGradient;

    return AppPressable(
      onPressed: onTap,
      borderRadius: AppRadius.cardRadius,
      scaleDown: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: AppRadius.cardRadius,
          boxShadow: [
            ...AppShadows.card(isDark: isDark),
            if (isActive)
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 20,
                spreadRadius: 0,
              ),
          ],
          border: isActive
              ? Border.all(color: AppColors.secondaryLight.withValues(alpha: 0.6), width: 1.5)
              : null,
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isCompleted)
                  Align(
                    alignment: Alignment.topRight,
                    child: Icon(
                      Icons.check_circle,
                      color: AppColors.secondaryLight.withValues(alpha: 0.9),
                      size: 18,
                    ),
                  ),
                const Spacer(),
                Icon(icon, color: AppColors.textOnPrimary, size: 36),
                const SizedBox(height: AppSpacing.md),
                Text(
                  label,
                  style: AppTextStyles.caption(color: AppColors.textOnPrimary).copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (timeLabel != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    timeLabel!,
                    style: AppTextStyles.caption(color: AppColors.textOnPrimary).copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
