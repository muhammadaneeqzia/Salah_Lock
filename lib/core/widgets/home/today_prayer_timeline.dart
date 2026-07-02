import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';

/// Home dashboard widget — today's five salahs at a glance.
class TodayPrayerTimeline extends ConsumerWidget {
  const TodayPrayerTimeline({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final schedule = ref.watch(prayerScheduleProvider);
    final dashboard = ref.watch(homeDashboardProvider);

    if (schedule.isEmpty) return const SizedBox.shrink();

    return PremiumCard(
      onTap: () => context.go(RoutePaths.prayer),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Today's salah",
                style: AppTextStyles.title(isDark: sl.isDark),
              ),
              const Spacer(),
              Text(
                '${dashboard.completedPrayers}/${dashboard.totalPrayers}',
                style: AppTextStyles.caption(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < schedule.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _PrayerPill(
                    label: schedule[i].name.apiKey.substring(0, 1),
                    time: schedule[i].timeFormatted,
                    isActive: schedule[i].isActive,
                    isCompleted: schedule[i].isCompleted,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerPill extends StatelessWidget {
  const _PrayerPill({
    required this.label,
    required this.time,
    required this.isActive,
    required this.isCompleted,
  });

  final String label;
  final String time;
  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    Color bg = sl.borderColor.withValues(alpha: 0.4);
    Color fg = sl.textSecondary;

    if (isCompleted) {
      bg = AppColors.prayerCompleted.withValues(alpha: 0.25);
      fg = AppColors.prayerCompleted;
    } else if (isActive) {
      bg = context.iconAccent.withValues(alpha: 0.2);
      fg = context.iconAccent;
    }

    return Column(
      children: [
        Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? Border.all(color: context.iconAccent, width: 1.5)
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
