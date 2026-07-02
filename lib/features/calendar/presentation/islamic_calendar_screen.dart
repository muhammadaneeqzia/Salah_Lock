import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/cards/premium_card.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/prayer/hijri_date_banner.dart';
import 'package:nimazapp/db/calendar/providers/islamic_calendar_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';

class IslamicCalendarScreen extends ConsumerWidget {
  const IslamicCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final hijriLabel = ref.watch(hijriDateLabelProvider);
    final hijriWeekday = ref.watch(hijriWeekdayProvider);
    final gregorianLabel = ref.watch(gregorianDateLabelProvider);
    final upcoming = ref.watch(upcomingIslamicEventsProvider);
    final holidays = ref.watch(islamicHolidaysApiProvider);
    final greg = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return SubPageScaffold(
      title: 'Islamic calendar',
      subtitle: 'Live Hijri date · occasions & holidays.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PremiumCard(
            gradient: sl.primaryGradient,
            child: Column(
              children: [
                if (hijriLabel.isNotEmpty)
                  Text(
                    hijriLabel,
                    style: AppTextStyles.displayMedium(color: Colors.white).copyWith(
                      fontSize: 26,
                    ),
                    textAlign: TextAlign.center,
                  )
                else
                  Text(
                    'Loading Hijri date…',
                    style: AppTextStyles.bodyMedium(color: Colors.white),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  gregorianLabel.isNotEmpty ? gregorianLabel : greg,
                  style: AppTextStyles.caption(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (hijriLabel.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            HijriDateBanner(
              hijriLabel: hijriLabel,
              weekday: hijriWeekday,
              gregorianLabel: gregorianLabel,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            'UPCOMING (YOUR HIJRI YEAR)',
            style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          upcoming.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Could not load events: $e'),
            data: (events) {
              if (events.isEmpty) {
                return Text(
                  'No upcoming occasions in database for this Hijri month.',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                );
              }
              return Column(
                children: events.map((e) => _EventTile(
                  title: e.title,
                  subtitle: e.description,
                  trailing: e.hijriLabel,
                  isMajor: e.isMajor,
                  icon: _iconFor(e.category),
                )).toList(),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'ALADHAN HOLIDAYS',
            style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          holidays.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (list) {
              if (list.isEmpty) {
                return Text(
                  'Holiday list loads when prayer times are available.',
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ),
                );
              }
              return Column(
                children: list.take(12).map((h) => _EventTile(
                  title: h.name,
                  subtitle: 'Gregorian: ${h.gregorianDate}',
                  trailing: h.hijriDate,
                  isMajor: true,
                  icon: Icons.celebration_outlined,
                )).toList(),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Confirm important dates with your local masjid and moon-sighting authority.',
            style: AppTextStyles.caption(
              isDark: sl.isDark,
              color: sl.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'ramadan':
        return Icons.nightlight_round;
      case 'eid':
        return Icons.celebration;
      case 'hajj':
        return Icons.mosque;
      default:
        return Icons.event;
    }
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.isMajor,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String trailing;
  final bool isMajor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: context.iconAccent.withValues(alpha: 0.12),
                borderRadius: AppRadius.mediumRadius,
              ),
              child: Icon(icon, color: context.iconAccent, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                        ),
                      ),
                      if (isMajor)
                        Icon(Icons.star, size: 16, color: context.iconAccent),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption(
                      isDark: sl.isDark,
                      color: sl.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              trailing,
              style: AppTextStyles.caption(
                isDark: sl.isDark,
                color: sl.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
