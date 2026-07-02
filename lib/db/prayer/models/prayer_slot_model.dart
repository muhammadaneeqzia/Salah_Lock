import 'package:nimazapp/db/prayer/models/prayer_name.dart';

class PrayerSlotModel {
  const PrayerSlotModel({
    required this.currentPrayer,
    required this.nextPrayer,
    required this.nextPrayerAt,
  });

  final PrayerName currentPrayer;
  final PrayerName nextPrayer;
  final DateTime nextPrayerAt;

  Duration remainingFrom(DateTime now) {
    final diff = nextPrayerAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }
}
