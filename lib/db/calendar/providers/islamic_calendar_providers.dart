import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/calendar/islamic_calendar_repository.dart';
import 'package:nimazapp/db/calendar/models/islamic_event_model.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/utils/hijri_formatter.dart';
import 'package:nimazapp/db/prayer/utils/hijri_parse.dart';

final islamicCalendarRepositoryProvider = Provider<IslamicCalendarRepository>((ref) {
  return IslamicCalendarRepository();
});

final upcomingIslamicEventsProvider =
    FutureProvider.autoDispose<List<IslamicEventModel>>((ref) async {
  final timings = ref.watch(prayerTimingsProvider);
  final hijri = timings?.date.hijri;
  final month = HijriParse.monthNumber(hijri);
  final day = HijriParse.day(hijri);

  return ref.read(islamicCalendarRepositoryProvider).fetchUpcomingFromDb(
        hijriMonth: month.toInt(),
        hijriDay: day,
      );
});

final islamicHolidaysApiProvider =
    FutureProvider.autoDispose<List<IslamicHolidayApiModel>>((ref) async {
  final timings = ref.watch(prayerTimingsProvider);
  final year = HijriParse.year(timings?.date.hijri);
  return ref.read(islamicCalendarRepositoryProvider).fetchHolidaysByHijriYear(year);
});

final hijriHeaderProvider = Provider<String>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  return HijriFormatter.format(timings?.date.hijri);
});
