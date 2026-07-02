import 'package:flutter/material.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_shadows.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';
import 'package:nimazapp/core/widgets/prayer/prayer_status_badge.dart';

enum PrayerCardStatus { pending, active, completed, missed }

class PrayerCard extends StatelessWidget {
  const PrayerCard({
    super.key,
    required this.prayerName,
    required this.time,
    required this.status,
    this.onTap,
    this.subtitle,
  });

  final String prayerName;
  final String time;
  final PrayerCardStatus status;
  final VoidCallback? onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final isActive = status == PrayerCardStatus.active;

    return Material(
      color: sl.cardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.largeRadius,
        side: BorderSide(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.4)
              : sl.borderColor,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: AppRadius.largeRadius,
            boxShadow: isActive ? AppShadows.glow(isDark: sl.isDark) : sl.cardShadow,
            gradient: isActive
                ? LinearGradient(
                    colors: AppColors.prayerActiveGradient.colors
                        .map((c) => c.withValues(alpha: 0.08))
                        .toList(),
                    begin: AppColors.prayerActiveGradient.begin,
                    end: AppColors.prayerActiveGradient.end,
                  )
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(prayerName, style: AppTextStyles.title(isDark: sl.isDark)),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        subtitle!,
                        style: AppTextStyles.caption(
                          isDark: sl.isDark,
                          color: sl.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    time,
                    style: AppTextStyles.prayerTime(isDark: sl.isDark),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PrayerStatusBadge(status: _mapStatus(status)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  PrayerBadgeStatus _mapStatus(PrayerCardStatus s) => switch (s) {
        PrayerCardStatus.pending => PrayerBadgeStatus.pending,
        PrayerCardStatus.active => PrayerBadgeStatus.active,
        PrayerCardStatus.completed => PrayerBadgeStatus.completed,
        PrayerCardStatus.missed => PrayerBadgeStatus.missed,
      };
}
