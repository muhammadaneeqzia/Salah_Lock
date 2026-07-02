import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_slot_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

abstract final class PrayerDetector {
  static PrayerSlotModel? detectSlot(
    PrayerTimingsModel timings, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final salatTimes = PrayerTimeParser.salatDateTimes(timings, referenceDate: current);

    if (salatTimes.length < PrayerName.salatSequence.length) {
      return null;
    }

    final ordered = PrayerName.salatSequence
        .map((name) => salatTimes[name]!)
        .toList();

    for (var i = ordered.length - 1; i >= 0; i--) {
      final prayerTime = ordered[i];
      if (current.isAfter(prayerTime) || current.isAtSameMomentAs(prayerTime)) {
        final isLast = i == ordered.length - 1;
        final nextPrayer = isLast
            ? PrayerName.fajr
            : PrayerName.salatSequence[i + 1];
        final nextAt = isLast
            ? ordered.first.add(const Duration(days: 1))
            : ordered[i + 1];

        return PrayerSlotModel(
          currentPrayer: PrayerName.salatSequence[i],
          nextPrayer: nextPrayer,
          nextPrayerAt: nextAt,
        );
      }
    }

    return PrayerSlotModel(
      currentPrayer: PrayerName.isha,
      nextPrayer: PrayerName.fajr,
      nextPrayerAt: ordered.first,
    );
  }
}
