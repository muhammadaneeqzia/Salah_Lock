import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/services/app_flow_provider.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/db/auth/providers/profile_stats_providers.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';
import 'package:nimazapp/db/settings/providers/settings_providers.dart';
import 'package:nimazapp/db/streaks/providers/streaks_providers.dart';
import 'package:nimazapp/db/tasbeeh/providers/tasbeeh_providers.dart';
import 'package:nimazapp/core/widgets/buttons/danger_button.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/app_scaffold.dart';
import 'package:nimazapp/core/widgets/navigation/page_header.dart';
import 'package:nimazapp/core/widgets/profile/profile_hero_card.dart';
import 'package:nimazapp/core/widgets/settings/settings_tile.dart';
import 'package:nimazapp/core/widgets/theme/theme_toggle.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/cards/feature_card.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshProfile());
  }

  Future<void> _refreshProfile() async {
    await Future.wait([
      ref.read(userProfileProvider.notifier).syncFromSupabase(),
      ref.read(homeDashboardProvider.notifier).refresh(),
      ref.read(prayerControllerProvider.notifier).refresh(),
      ref.read(streaksProvider.notifier).reload(),
    ]);
    ref.invalidate(achievementsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(userPreferencesProvider);
    final tasbeehTotal = ref.watch(tasbeehTotalCountProvider);
    final prefNotifier = ref.read(userPreferencesProvider.notifier);
    final profile = ref.watch(userProfileProvider);
    final dashboard = ref.watch(homeDashboardProvider);
    final locationLabel = ref.watch(prayerLocationLabelProvider);
    final next = ref.watch(nextPrayerProvider);
    final nextTime = ref.watch(homeNextPrayerTimeProvider);
    final streakDays = ref.watch(profileStreakDaysProvider);
    final weekPrayers = ref.watch(profileWeekPrayersProvider);
    final focusLabel = ref.watch(profileFocusTimeLabelProvider);
    final lockedApps = ref.watch(profileLockedAppsCountProvider);
    final sl = context.slTheme;

    final statsLoading = profile.isLoading || dashboard.isLoading;

    return AppScaffold(
      useGradientBackground: false,
      body: RefreshIndicator(
        onRefresh: _refreshProfile,
        child: AppScrollBody(
          children: [
            const PageHeader(
              title: 'Profile',
              subtitle: 'Live from your SalahLock account',
            ),
            ProfileHeroCard(
              name: profile.displayName,
              email: profile.email.isNotEmpty
                  ? profile.email
                  : 'Not signed in',
              phone: profile.phone.isNotEmpty ? profile.phone : null,
              city: profile.city.isNotEmpty ? profile.city : null,
              streakDays: '$streakDays',
              prayersThisWeek: '$weekPrayers',
              focusTimeLabel: focusLabel,
              isLoading: statsLoading,
              onEdit: () async {
                await context.push(RoutePaths.profileEdit);
                if (mounted) await _refreshProfile();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your salah today',
                    style: AppTextStyles.title(isDark: sl.isDark),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (dashboard.isLoading)
                    const LinearProgressIndicator(minHeight: 2)
                  else ...[
                    Text(
                      '${dashboard.completedPrayers} of ${dashboard.totalPrayers} prayers completed',
                      style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Streak: $streakDays days'
                      '${profile.city.isNotEmpty ? ' · ${profile.city}' : ''}',
                      style: AppTextStyles.caption(
                        isDark: sl.isDark,
                        color: sl.textSecondary,
                      ),
                    ),
                    if (lockedApps > 0) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$lockedApps apps in lock list · $focusLabel locked today',
                        style: AppTextStyles.caption(
                          isDark: sl.isDark,
                          color: sl.textSecondary,
                        ),
                      ),
                    ],
                    if (next != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Next: ${next.apiKey}${nextTime != null ? ' at $nextTime' : ''}',
                        style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (locationLabel.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Prayer times for $locationLabel',
                        style: AppTextStyles.caption(
                          isDark: sl.isDark,
                          color: sl.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _SectionLabel('Discover'),
            FeatureCard(
              title: 'Mosques near me',
              description: 'Map of masjids around your location',
              icon: Icons.map_outlined,
              onTap: () => context.push(RoutePaths.featureMosques),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Qibla compass',
              description: 'Live direction to the Kaaba',
              icon: Icons.explore_outlined,
              onTap: () => context.push(RoutePaths.featureQibla),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Islamic calendar',
              description: 'Hijri date & key occasions',
              icon: Icons.calendar_month_outlined,
              onTap: () => context.push(RoutePaths.featureCalendar),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _SectionLabel('Spiritual tools'),
            FeatureCard(
              title: 'Tasbeeh',
              description: '$tasbeehTotal on counters · Supabase live sync',
              icon: Icons.fingerprint_outlined,
              onTap: () => context.push(RoutePaths.featureDhikr),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Dua library',
              description: 'Arabic duas · bookmark to save',
              icon: Icons.menu_book_outlined,
              onTap: () => context.push(RoutePaths.featureDua),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Saved duas',
              description: 'Bookmarks synced to your account',
              icon: Icons.bookmark_outline,
              onTap: () => context.push(RoutePaths.featureSavedDuas),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Morning & evening adhkar',
              description: 'Dhikr with built-in counter',
              icon: Icons.wb_twilight_outlined,
              onTap: () => context.push(RoutePaths.featureAdhkar),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Names of Allah',
              description: 'Asma ul-Husna · tap to copy',
              icon: Icons.auto_awesome_outlined,
              onTap: () => context.push(RoutePaths.featureAsma),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Ramadan hub',
              description: 'Fasting tracker · synced to cloud',
              icon: Icons.nightlight_round,
              onTap: () => context.push(RoutePaths.featureRamadan),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Zakat calculator',
              description: 'Estimate 2.5% on eligible wealth',
              icon: Icons.calculate_outlined,
              onTap: () => context.push(RoutePaths.featureZakat),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Salah insights',
              description: '30-day completion & on-time rate',
              icon: Icons.insights_outlined,
              onTap: () => context.push(RoutePaths.featureInsights),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Prayer history',
              description: 'Last 7–90 days from your account',
              icon: Icons.history,
              onTap: () => context.push(RoutePaths.featurePrayerHistory),
            ),
            const SizedBox(height: AppSpacing.md),
            FeatureCard(
              title: 'Monthly prayer times',
              description: 'Full month at your location',
              icon: Icons.calendar_view_month_outlined,
              onTap: () => context.push(RoutePaths.featurePrayerMonthly),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _SectionLabel('Preferences'),
            SettingsGroup(
              children: [
                SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Prayer alerts & reminders',
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => context.push(RoutePaths.settingsNotifications),
                ),
                SettingsTile(
                  icon: Icons.mosque_outlined,
                  title: 'Prayer settings',
                  subtitle: profile.city.isNotEmpty
                      ? '${profile.city} · method ${profile.prayerCalcMethod}'
                      : 'Method ${profile.prayerCalcMethod}',
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => context.push(RoutePaths.settingsPrayer),
                ),
                SettingsToggleTile(
                  icon: Icons.auto_awesome,
                  title: 'Focus session',
                  subtitle: dashboard.focusSessionEnabled
                      ? 'On · synced to cloud'
                      : 'Off · synced to cloud',
                  value: dashboard.focusSessionEnabled,
                  onChanged: (v) =>
                      ref.read(homeDashboardProvider.notifier).setFocusSession(v),
                ),
                SettingsTile(
                  icon: Icons.phonelink_lock_outlined,
                  title: 'App lock schedule',
                  subtitle: lockedApps > 0
                      ? '$lockedApps apps · pause during salah'
                      : 'Apps paused during salah',
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => context.go(RoutePaths.lockStatus),
                ),
                SettingsToggleTile(
                  icon: Icons.do_not_disturb_on_total_silence_outlined,
                  title: 'Focus mode',
                  subtitle: 'Silence notifications during prayer',
                  value: prefs.focusMode,
                  onChanged: prefNotifier.setFocusMode,
                ),
                SettingsTile(
                  icon: Icons.shield_outlined,
                  title: 'Privacy & data',
                  subtitle: 'Your data stays on your account',
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => context.push(RoutePaths.settingsPrivacy),
                  showDivider: false,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const _SectionLabel('Appearance'),
            const ThemeToggleCard(),
            const SizedBox(height: AppSpacing.lg),
            const _SectionLabel('Support'),
            SettingsGroup(
              children: [
                SettingsTile(
                  icon: Icons.help_outline,
                  title: 'Help center',
                  subtitle: 'FAQs, email & tips',
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => context.push(RoutePaths.helpCenter),
                ),
                SettingsTile(
                  icon: Icons.star_outline,
                  title: 'Rate SalahLock',
                  onTap: () => AppSnackBar.show(
                    context,
                    message: 'Thank you for your support!',
                    type: AppSnackBarType.success,
                  ),
                  showDivider: false,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumCard(
              onTap: () => context.push(RoutePaths.designShowcase),
              child: Row(
                children: [
                  const ThemedIcon(Icons.palette_outlined),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Design showcase (dev)',
                      style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                    ),
                  ),
                  const ThemedIcon(Icons.chevron_right, muted: true),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            DangerButton(
              label: 'Log out',
              outlined: true,
              onPressed: () async {
                await ref.read(appFlowProvider.notifier).signOut();
                if (context.mounted) context.go(RoutePaths.authWelcome);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DangerButton(
              label: 'Reset onboarding (demo)',
              onPressed: () async {
                await ref.read(appFlowProvider.notifier).resetForDemo();
                if (context.mounted) context.go(RoutePaths.splash);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: sl.textSecondary,
        ),
      ),
    );
  }
}
