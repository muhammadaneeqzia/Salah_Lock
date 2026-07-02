import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/dashboard/activity_chart_card.dart';
import 'package:nimazapp/core/widgets/navigation/app_scaffold.dart';
import 'package:nimazapp/core/widgets/navigation/page_header.dart';
import 'package:nimazapp/core/widgets/navigation/section_header.dart';
import 'package:nimazapp/core/widgets/streaks/streak_summary_card.dart';
import 'package:nimazapp/db/settings/providers/settings_providers.dart';
import 'package:nimazapp/db/streaks/providers/streaks_providers.dart';
import 'package:nimazapp/db/streaks/repositories/streaks_repository.dart';

class StreaksScreen extends ConsumerWidget {
  const StreaksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final data = ref.watch(streaksProvider);
    final achievements = ref.watch(achievementsProvider);

    ref.watch(streaksProvider.notifier);

    if (data.isLoading) {
      return const AppScaffold(
        useGradientBackground: false,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return AppScaffold(
      useGradientBackground: false,
      body: RefreshIndicator(
        onRefresh: () => ref.read(streaksProvider.notifier).reload(),
        child: AppScrollBody(
          children: [
            const PageHeader(
              title: 'Streaks',
              subtitle: 'Live from your prayer logs',
            ),
            StreakSummaryCard(
              streakCount: data.streakCount,
              weekProgress: data.weekProgress,
              counterLabel: 'Day streak',
            ),
            Text(
              'Today: ${data.completedToday} / ${data.totalToday} salah',
              style: AppTextStyles.caption(
                isDark: sl.isDark,
                color: sl.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ActivityChartCard(
              title: 'Prayer consistency',
              values: data.weeklyScores,
            ),
            const SectionHeader(title: 'Last 28 days'),
            PremiumCard(
              child: _MonthGrid(days: data.monthDays, isDark: sl.isDark),
            ),
            const SectionHeader(title: 'Achievements'),
            achievements.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _AchievementBadges(
                data: data,
                earnedKeys: const {},
              ),
              data: (earned) => _AchievementBadges(
                data: data,
                earnedKeys: earned.map((e) => e.badgeKey).toSet(),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _AchievementBadges extends StatelessWidget {
  const _AchievementBadges({
    required this.data,
    required this.earnedKeys,
  });

  final StreaksState data;
  final Set<String> earnedKeys;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 340 ? 2 : 1;
        final gap = columns > 1 ? AppSpacing.md : 0.0;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            _badge(
              context,
              '7 Day',
              Icons.emoji_events_outlined,
              earnedKeys.contains('streak_7') || data.streakCount >= 7,
              itemWidth,
            ),
            _badge(
              context,
              'Fajr Hero',
              Icons.wb_twilight,
              earnedKeys.contains('fajr_hero'),
              itemWidth,
            ),
            _badge(
              context,
              '30 Day',
              Icons.military_tech_outlined,
              earnedKeys.contains('streak_30') || data.streakCount >= 30,
              itemWidth,
            ),
            _badge(
              context,
              'Verified',
              Icons.verified_outlined,
              earnedKeys.contains('verified_5'),
              itemWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _badge(
    BuildContext context,
    String label,
    IconData icon,
    bool earned,
    double width,
  ) {
    final sl = context.slTheme;
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: earned
              ? AppColors.secondary.withValues(alpha: 0.12)
              : sl.shimmerBase,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: earned
                ? AppColors.secondary.withValues(alpha: 0.3)
                : sl.borderColor,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: earned ? AppColors.secondary : sl.textSecondary,
              size: 28,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.days, required this.isDark});

  final List<StreakDayModel> days;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat.yMMMM().format(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(monthLabel, style: AppTextStyles.title(isDark: isDark)),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: days.map((d) {
            final completed = d.allDone;
            return Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: completed
                    ? AppColors.prayerCompleted.withValues(alpha: 0.25)
                    : context.slTheme.borderColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: completed
                  ? const Icon(Icons.check, size: 16, color: AppColors.prayerCompleted)
                  : null,
            );
          }).toList(),
        ),
      ],
    );
  }
}
