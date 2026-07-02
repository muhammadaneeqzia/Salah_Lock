import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/prayer/models/prayer_calendar_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/providers/prayer_ui_providers.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

final prayerMonthlyProvider =
    FutureProvider.autoDispose<PrayerCalendarModel?>((ref) async {
  return ref.read(prayerControllerProvider.notifier).loadMonthlyCalendar();
});

class PrayerMonthlyScreen extends ConsumerWidget {
  const PrayerMonthlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final location = ref.watch(prayerLocationLabelProvider);
    final calendar = ref.watch(prayerMonthlyProvider);
    final now = DateTime.now();

    return SubPageScaffold(
      title: 'Monthly prayer times',
      subtitle: location.isNotEmpty
          ? '$location · ${DateFormat.yMMMM().format(now)}'
          : DateFormat.yMMMM().format(now),
      child: calendar.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Could not load calendar: $e'),
        data: (model) {
          if (model == null || model.days.isEmpty) {
            return const Text('Enable location in Prayer settings first.');
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: model.days.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final day = model.days[index];
              final fajr = _fmt(model, day, PrayerName.fajr);
              final maghrib = _fmt(model, day, PrayerName.maghrib);
              final isToday = day.day == now.day;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isToday
                      ? context.iconAccent.withValues(alpha: 0.2)
                      : sl.borderColor,
                  child: Text(
                    '${day.day}',
                    style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
                      fontWeight: isToday ? FontWeight.bold : null,
                    ),
                  ),
                ),
                title: Text(
                  isToday ? 'Today' : 'Day ${day.day}',
                  style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                ),
                subtitle: Text('Fajr $fajr · Maghrib $maghrib'),
                isThreeLine: false,
              );
            },
          );
        },
      ),
    );
  }

  String _fmt(
    PrayerCalendarModel model,
    PrayerCalendarDayModel day,
    PrayerName name,
  ) {
    final raw = day.timings.timeFor(name);
    if (raw == null) return '—';
    final dt = PrayerTimeParser.parseOnDate(
      raw,
      DateTime(model.year, model.month, day.day),
    );
    return DateFormat.jm().format(dt);
  }
}
