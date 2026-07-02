import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/home/models/user_prayer_log_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/utils/hijri_formatter.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

class PrayerScheduleItem {
  const PrayerScheduleItem({
    required this.name,
    required this.displayName,
    required this.timeFormatted,
    required this.icon,
    required this.isActive,
    required this.isCompleted,
    this.log,
  });

  final PrayerName name;
  final String displayName;
  final String timeFormatted;
  final IconData icon;
  final bool isActive;
  final bool isCompleted;
  final UserPrayerLogModel? log;
}

final prayerLocationLabelProvider = Provider<String>((ref) {
  return ref.watch(prayerControllerProvider).locationLabel;
});

final hijriDateLabelProvider = Provider<String>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  return HijriFormatter.format(timings?.date.hijri);
});

final hijriWeekdayProvider = Provider<String>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  return HijriFormatter.weekday(timings?.date.hijri);
});

final gregorianDateLabelProvider = Provider<String>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  return timings?.date.readable ?? '';
});

final sunriseTimeLabelProvider = Provider<String?>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  return _formatTime(timings, PrayerName.sunrise);
});

String? _formatTime(
  PrayerTimingsModel? timings,
  PrayerName name, {
  int iqamahOffsetMinutes = 0,
}) {
  if (timings == null) return null;
  final raw = timings.timeFor(name);
  if (raw == null) return null;
  var dt = PrayerTimeParser.parseOnDate(raw, DateTime.now());
  if (iqamahOffsetMinutes > 0) {
    dt = dt.add(Duration(minutes: iqamahOffsetMinutes));
  }
  return DateFormat.jm().format(dt);
}

final prayerScheduleProvider = Provider<List<PrayerScheduleItem>>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  final slot = ref.watch(prayerSlotProvider);
  final dashboard = ref.watch(homeDashboardProvider);

  if (timings == null) return const [];

  const icons = {
    PrayerName.fajr: Icons.wb_twilight,
    PrayerName.dhuhr: Icons.wb_sunny_outlined,
    PrayerName.asr: Icons.wb_cloudy_outlined,
    PrayerName.maghrib: Icons.wb_sunny,
    PrayerName.isha: Icons.nightlight_round,
  };

  final iqamah = ref.watch(userProfileProvider).iqamahOffsetMinutes;

  return PrayerName.salatSequence.map((name) {
    final log = dashboard.logFor(name.apiKey);
    final isCurrent = slot?.currentPrayer == name;
    final isCompleted = log?.isCompleted ?? false;
    final time = _formatTime(timings, name, iqamahOffsetMinutes: iqamah) ?? '—';
    return PrayerScheduleItem(
      name: name,
      displayName: iqamah > 0 ? '${name.apiKey} (iqamah)' : '${name.apiKey} Salah',
      timeFormatted: time,
      icon: icons[name] ?? Icons.mosque_outlined,
      isActive: isCurrent && !isCompleted,
      isCompleted: isCompleted,
      log: log,
    );
  }).toList();
});
