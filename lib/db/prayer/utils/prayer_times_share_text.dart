import 'package:intl/intl.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';
import 'package:nimazapp/db/prayer/utils/hijri_formatter.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

abstract final class PrayerTimesShareText {
  static String build({
    required PrayerTimingsModel timings,
    required String locationLabel,
  }) {
    final buffer = StringBuffer('SalahLock — Prayer times\n');
    if (locationLabel.isNotEmpty) {
      buffer.writeln('Location: $locationLabel');
    }
    final hijri = HijriFormatter.format(timings.date.hijri);
    if (hijri.isNotEmpty) buffer.writeln('Hijri: $hijri');
    if (timings.date.readable != null) {
      buffer.writeln('Date: ${timings.date.readable}');
    }
    buffer.writeln('');

    final fmt = DateFormat.jm();
    for (final name in PrayerName.salatSequence) {
      final raw = timings.timeFor(name);
      if (raw == null) continue;
      final dt = PrayerTimeParser.parseOnDate(raw, DateTime.now());
      buffer.writeln('${name.apiKey}: ${fmt.format(dt)}');
    }

    final sunrise = timings.timeFor(PrayerName.sunrise);
    if (sunrise != null) {
      final dt = PrayerTimeParser.parseOnDate(sunrise, DateTime.now());
      buffer.writeln('Sunrise: ${fmt.format(dt)}');
    }

    return buffer.toString().trim();
  }
}
