import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';

enum PrayerBadgeStatus { pending, active, completed, missed }

class PrayerStatusBadge extends StatelessWidget {
  const PrayerStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final PrayerBadgeStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = _style(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: compact ? AppSpacing.xs : AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.circularRadius,
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(color: color).copyWith(
          fontWeight: FontWeight.w600,
          fontSize: compact ? 11 : 12,
        ),
      ),
    );
  }

  (String, Color, Color) _style(BuildContext context) => switch (status) {
        PrayerBadgeStatus.pending => (
            'Upcoming',
            context.slTheme.prayerPending,
            context.slTheme.prayerPending.withValues(alpha: 0.15),
          ),
        PrayerBadgeStatus.active => (
            'Now',
            AppColors.prayerActive,
            AppColors.prayerActive.withValues(alpha: 0.15),
          ),
        PrayerBadgeStatus.completed => (
            'Done',
            AppColors.prayerCompleted,
            AppColors.prayerCompleted.withValues(alpha: 0.15),
          ),
        PrayerBadgeStatus.missed => (
            'Missed',
            AppColors.prayerMissed,
            AppColors.prayerMissed.withValues(alpha: 0.15),
          ),
      };
}
