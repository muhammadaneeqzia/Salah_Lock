import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/effects/islamic_geometric_pattern.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/wavy_header.dart';
import 'package:nimazapp/core/widgets/prayer/hijri_date_banner.dart';
import 'package:nimazapp/core/widgets/prayer/prayer_grid_card.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';
import 'package:nimazapp/db/prayer/utils/prayer_times_share_text.dart';

class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final schedule = ref.watch(prayerScheduleProvider);
    final loading = ref.watch(prayerLoadingProvider);
    final locationLabel = ref.watch(prayerLocationLabelProvider);
    final hijriLabel = ref.watch(hijriDateLabelProvider);
    final hijriWeekday = ref.watch(hijriWeekdayProvider);
    final gregorianLabel = ref.watch(gregorianDateLabelProvider);
    final sunrise = ref.watch(sunriseTimeLabelProvider);
    final next = ref.watch(nextPrayerProvider);
    final nextTime = ref.watch(homeNextPrayerTimeProvider);
    final timings = ref.watch(prayerTimingsProvider);
    final error = ref.watch(prayerErrorProvider);

    ref.watch(prayerControllerProvider);

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: IslamicGeometricPattern(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const WavyHeaderSection(
                title: 'Prayer times',
                showThemeToggle: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      locationLabel.isNotEmpty
                          ? locationLabel
                          : 'Based on your location',
                      style: AppTextStyles.caption(
                        isDark: sl.isDark,
                        color: sl.textSecondary,
                      ),
                    ),
                    if (sunrise != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Sunrise $sunrise',
                        style: AppTextStyles.caption(
                          isDark: sl.isDark,
                          color: sl.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hijriLabel.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                    AppSpacing.screenPadding,
                    0,
                  ),
                  child: HijriDateBanner(
                    hijriLabel: hijriLabel,
                    weekday: hijriWeekday,
                    gregorianLabel: gregorianLabel,
                  ),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: Text(
                    'Using saved city — allow location for GPS times',
                    style: AppTextStyles.caption(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                ),
              if (next != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                  ),
                  child: _NextPrayerBanner(
                    prayerName: next.apiKey,
                    time: nextTime ?? '—',
                    isDark: sl.isDark,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _QiblaBanner(
                        onTap: () => context.push(RoutePaths.featureQibla),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filledTonal(
                      tooltip: 'Copy today\'s times',
                      onPressed: timings == null
                          ? null
                          : () {
                              final text = PrayerTimesShareText.build(
                                timings: timings,
                                locationLabel: locationLabel,
                              );
                              Clipboard.setData(ClipboardData(text: text));
                              AppSnackBar.show(
                                context,
                                message: 'Prayer times copied',
                                type: AppSnackBarType.success,
                              );
                            },
                      icon: const Icon(Icons.ios_share_outlined),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: loading && schedule.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: () => ref
                            .read(prayerControllerProvider.notifier)
                            .refresh(forceRefresh: true),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenPadding,
                            AppSpacing.md,
                            AppSpacing.screenPadding,
                            AppSpacing.section,
                          ),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: AppSpacing.md,
                              crossAxisSpacing: AppSpacing.md,
                              childAspectRatio: 1,
                            ),
                            itemCount: schedule.length,
                            itemBuilder: (context, index) {
                              final item = schedule[index];
                              return PrayerGridCard(
                                label: item.displayName,
                                icon: item.icon,
                                timeLabel: item.timeFormatted,
                                isActive: item.isActive,
                                isCompleted: item.isCompleted,
                                onTap: () => _onPrayerTap(context, ref, item),
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onPrayerTap(
    BuildContext context,
    WidgetRef ref,
    PrayerScheduleItem item,
  ) async {
    if (item.isCompleted) {
      AppSnackBar.show(
        context,
        message: '${item.name.apiKey} already marked complete',
        type: AppSnackBarType.info,
      );
      return;
    }

    final mark = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.displayName,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Mark this prayer as completed?'),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('I prayed'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );

    if (mark != true || !context.mounted) return;

    await ref.read(homeDashboardProvider.notifier).completePrayerByName(
          item.name.apiKey,
          onTime: item.isActive,
        );

    if (context.mounted) {
      AppSnackBar.show(
        context,
        message: '${item.name.apiKey} marked complete',
        type: AppSnackBarType.success,
      );
    }
  }
}

class _NextPrayerBanner extends StatelessWidget {
  const _NextPrayerBanner({
    required this.prayerName,
    required this.time,
    required this.isDark,
  });

  final String prayerName;
  final String time;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.slTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.slTheme.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next adhan: $prayerName',
                  style: AppTextStyles.title(isDark: isDark),
                ),
                Text(
                  time,
                  style: AppTextStyles.prayerTime(isDark: isDark),
                ),
              ],
            ),
          ),
          Icon(Icons.notifications_active, color: context.iconAccent),
        ],
      ),
    );
  }
}

class _QiblaBanner extends StatelessWidget {
  const _QiblaBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Material(
      color: sl.cardBackground,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.explore, color: context.iconAccent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Qibla compass',
                  style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                ),
              ),
              Icon(Icons.chevron_right, color: context.iconMuted, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
