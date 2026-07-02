import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.trend,
    this.trendPositive = true,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? trend;
  final bool trendPositive;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: sl.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sl.borderColor),
        boxShadow: sl.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Icon(icon, color: context.colors.primary, size: 24),
          if (icon != null) const SizedBox(height: AppSpacing.md),
          Text(
            value,
            style: AppTextStyles.headline(isDark: sl.isDark),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
          ),
          if (trend != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              trend!,
              style: AppTextStyles.caption(
                isDark: sl.isDark,
                color: trendPositive ? sl.prayerCompleted : context.colors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
