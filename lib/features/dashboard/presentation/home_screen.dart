import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';
import 'package:nimazapp/db/home/models/user_prayer_log_model.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/core/widgets/home/daily_inspiration_card.dart';
import 'package:nimazapp/core/widgets/home/explore_features_row.dart';
import 'package:nimazapp/core/widgets/home/ramadan_banner.dart';
import 'package:nimazapp/core/widgets/home/today_prayer_timeline.dart';
import 'package:nimazapp/core/widgets/home/upcoming_events_card.dart';
import 'package:nimazapp/core/widgets/prayer/hijri_date_banner.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/animations/fade_animation.dart';
import 'package:nimazapp/core/widgets/cards/glass_card.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/cards/prayer_card.dart';
import 'package:nimazapp/core/widgets/dashboard/activity_chart_card.dart';
import 'package:nimazapp/core/widgets/dashboard/daily_progress_card.dart';
import 'package:nimazapp/core/widgets/dashboard/greeting_header.dart';
import 'package:nimazapp/core/widgets/dashboard/quick_action_chip.dart';
import 'package:nimazapp/core/widgets/effects/prayer_glow_indicator.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/app_scaffold.dart';
import 'package:nimazapp/core/widgets/navigation/section_header.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/core/widgets/theme/theme_toggle.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  PrayerCardStatus _cardStatus({
    UserPrayerLogModel? log,
    required bool isCurrentSalah,
  }) {
    if (log != null) {
      switch (log.status) {
        case 'completed':
          return PrayerCardStatus.completed;
        case 'active':
          return PrayerCardStatus.active;
        case 'missed':
          return PrayerCardStatus.missed;
      }
    }
    if (isCurrentSalah) return PrayerCardStatus.active;
    return PrayerCardStatus.pending;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final profile = ref.watch(userProfileProvider);
    final dashboard = ref.watch(homeDashboardProvider);
    final currentPrayer = ref.watch(currentPrayerProvider);
    final prayerLoading = ref.watch(prayerLoadingProvider);
    final currentTime = ref.watch(homeCurrentPrayerTimeProvider);
    final nextLabel = ref.watch(homeNextPrayerLabelProvider);
    final nextTime = ref.watch(homeNextPrayerTimeProvider);
    final nextSummary = ref.watch(homeNextPrayerSummaryProvider);
    final locationLabel = ref.watch(prayerLocationLabelProvider);
    final hijriLabel = ref.watch(hijriDateLabelProvider);
    final hijriWeekday = ref.watch(hijriWeekdayProvider);
    final gregorianLabel = ref.watch(gregorianDateLabelProvider);
    final prefs = ref.watch(userPreferencesProvider);
    final focusSubtitle = ref.watch(homeFocusSubtitleProvider);
    final prayerError = ref.watch(prayerErrorProvider);

    ref.watch(prayerControllerProvider);

    final firstName = profile.name.split(' ').first;
    final currentName = currentPrayer?.apiKey ?? '—';
    final currentLog = currentPrayer != null
        ? dashboard.logFor(currentPrayer.apiKey)
        : null;
    final lockedCount =
        dashboard.lockedApps.where((a) => a.isActive).length;
    final isOnTime = currentLog?.onTime ?? true;

    if (dashboard.isLoading && prayerLoading && currentPrayer == null) {
      return const AppScaffold(
        useGradientBackground: false,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return AppScaffold(
      useGradientBackground: false,
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(homeDashboardProvider.notifier).refresh();
          await ref.read(prayerControllerProvider.notifier).refresh(
                forceRefresh: true,
              );
        },
        child: AppScrollBody(
          children: [
            GreetingHeader(
              greeting: '${_greeting()}, $firstName',
              subtitle: locationLabel.isNotEmpty
                  ? '$locationLabel · live prayer times'
                  : profile.city.isNotEmpty
                      ? '${profile.city} · live prayer times'
                      : 'May your salah bring you peace today.',
              trailing: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrayerGlowIndicator(size: 14),
                  SizedBox(width: AppSpacing.sm),
                  ThemeToggle(compact: true),
                ],
              ),
            ),
            if (hijriLabel.isNotEmpty)
              FadeAnimation(
                delay: const Duration(milliseconds: 80),
                child: HijriDateBanner(
                  hijriLabel: hijriLabel,
                  weekday: hijriWeekday,
                  gregorianLabel: gregorianLabel,
                ),
              ),
            if (prefs.prayerReminders)
              FadeAnimation(
                delay: const Duration(milliseconds: 90),
                child: PremiumCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: context.iconAccent,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          prefs.adhanSound
                              ? 'Adhan alerts on for your location'
                              : 'Prayer time alerts scheduled',
                          style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.push(RoutePaths.settingsNotifications),
                        child: const Text('Settings'),
                      ),
                    ],
                  ),
                ),
              ),
            const FadeAnimation(
              delay: Duration(milliseconds: 95),
              child: TodayPrayerTimeline(),
            ),
            const FadeAnimation(
              delay: Duration(milliseconds: 96),
              child: RamadanBanner(),
            ),
            const FadeAnimation(
              delay: Duration(milliseconds: 97),
              child: DailyInspirationCard(),
            ),
            const FadeAnimation(
              delay: Duration(milliseconds: 98),
              child: UpcomingEventsCard(),
            ),
            FadeAnimation(
              delay: const Duration(milliseconds: 100),
              child: ActivePrayerGlowCard(
                isActive: currentPrayer != null,
                child: PrayerCard(
                  prayerName: currentName,
                  time: currentTime ?? '—',
                  status: _cardStatus(
                    log: currentLog,
                    isCurrentSalah: currentPrayer != null,
                  ),
                  subtitle: lockedCount > 0
                      ? '$lockedCount apps locked · verify to unlock'
                      : 'No apps locked · verify when ready',
                  onTap: () => context.go(RoutePaths.prayer),
                ),
              ),
            ),
            PremiumCard(
              animateIn: true,
              delay: const Duration(milliseconds: 150),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nextLabel,
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                        if (nextTime != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            nextTime,
                            style: AppTextStyles.title(isDark: sl.isDark),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          nextSummary,
                          style: AppTextStyles.prayerTime(isDark: sl.isDark),
                        ),
                        if (prayerError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              'City-based times (enable GPS for precision)',
                              style: AppTextStyles.caption(
                                isDark: sl.isDark,
                                color: sl.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: context.iconAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isOnTime ? 'On time' : 'Late',
                      style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
                        color: context.iconAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            DailyProgressCard(
              completedPrayers: dashboard.completedPrayers,
              totalPrayers: dashboard.totalPrayers,
            ),
            PremiumCard(
              child: Row(
                children: [
                  ThemedIcon(Icons.phonelink_lock),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Locked apps',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          dashboard.lockedAppsLabel,
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${dashboard.lockedMinutes}m',
                    style: AppTextStyles.title(isDark: sl.isDark),
                  ),
                ],
              ),
            ),
            GlassCard(
              child: Text(
                '“Verily, prayer restrains from shameful deeds.”',
                style: AppTextStyles.lockMessage(
                  color: sl.isDark ? Colors.white70 : AppColors.textPrimary,
                ).copyWith(fontSize: 18),
                textAlign: TextAlign.center,
              ),
            ),
            ActivityChartCard(
              title: 'Weekly consistency',
              values: dashboard.weeklyScores,
            ),
            PremiumCard(
              child: Row(
                children: [
                  ThemedIcon(Icons.auto_awesome),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Focus session',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          focusSubtitle,
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: dashboard.focusSessionEnabled,
                    onChanged: (v) => ref
                        .read(homeDashboardProvider.notifier)
                        .setFocusSession(v),
                  ),
                ],
              ),
            ),
            PremiumCard(
              onTap: () => context.push(RoutePaths.featurePrayerHistory),
              child: Row(
                children: [
                  ThemedIcon(Icons.history),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prayer history',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          'See past 30 days of logged salah',
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const ThemedIcon(Icons.chevron_right, muted: true),
                ],
              ),
            ),
            PremiumCard(
              onTap: () => context.push(RoutePaths.featureInsights),
              child: Row(
                children: [
                  ThemedIcon(Icons.insights_outlined),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Salah insights',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          'Streak ${dashboard.streakCount} days · your data only',
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ThemedIcon(Icons.chevron_right, muted: true),
                ],
              ),
            ),
            PremiumCard(
              onTap: () => context.push(RoutePaths.featureMosques),
              child: Row(
                children: [
                  ThemedIcon(Icons.map_outlined),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mosques near me',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          'Find masjids on the map',
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ThemedIcon(Icons.chevron_right, muted: true),
                ],
              ),
            ),
            PremiumCard(
              onTap: () => context.push(RoutePaths.featureQibla),
              child: Row(
                children: [
                  ThemedIcon(Icons.explore_outlined),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Qibla direction',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          'Live compass toward the Kaaba',
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ThemedIcon(Icons.chevron_right, muted: true),
                ],
              ),
            ),
            PremiumCard(
              onTap: () => context.push(RoutePaths.featureDhikr),
              child: Row(
                children: [
                  ThemedIcon(Icons.fingerprint_outlined),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dhikr counter',
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        Text(
                          'Count after prayer before unlock',
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ThemedIcon(Icons.chevron_right, muted: true),
                ],
              ),
            ),
            const SectionHeader(title: 'Explore app'),
            const ExploreFeaturesRow(),
            const SizedBox(height: AppSpacing.md),
            const SectionHeader(title: 'Quick actions'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  QuickActionChip(
                    label: 'Lock Apps',
                    icon: Icons.lock_outline,
                    onTap: () => context.go(RoutePaths.lockStatus),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  QuickActionChip(
                    label: 'Verify',
                    icon: Icons.verified_outlined,
                    onTap: () async {
                      final name = ref.read(currentPrayerProvider);
                      if (name == null) {
                        AppSnackBar.show(
                          context,
                          message: 'No active prayer right now',
                          type: AppSnackBarType.info,
                        );
                        return;
                      }
                      await ref
                          .read(homeDashboardProvider.notifier)
                          .completeCurrentPrayer();
                      if (context.mounted) {
                        AppSnackBar.show(
                          context,
                          message: '${name.apiKey} marked complete',
                          type: AppSnackBarType.success,
                        );
                      }
                    },
                  ),
                  const SizedBox(width: AppSpacing.md),
                  QuickActionChip(
                    label: 'Profile',
                    icon: Icons.person_outline,
                    onTap: () => context.go(RoutePaths.profile),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
