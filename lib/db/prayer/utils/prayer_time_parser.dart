import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';

abstract final class PrayerTimeParser {
  static String normalizeTimeString(String raw) {
    final trimmed = raw.trim();
    final paren = trimmed.indexOf('(');
    if (paren > 0) return trimmed.substring(0, paren).trim();
    return trimmed;
  }

  static DateTime parseOnDate(String timeRaw, DateTime date) {
    final clean = normalizeTimeString(timeRaw);
    final parts = clean.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static Map<PrayerName, DateTime> salatDateTimes(
    PrayerTimingsModel timings, {
    DateTime? referenceDate,
  }) {
    final ref = referenceDate ?? DateTime.now();
    final result = <PrayerName, DateTime>{};

    for (final name in PrayerName.salatSequence) {
      final raw = timings.timeFor(name);
      if (raw != null) {
        result[name] = parseOnDate(raw, ref);
      }
    }
    return result;
  }
}
