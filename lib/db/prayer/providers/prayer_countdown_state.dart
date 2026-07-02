import 'package:nimazapp/db/prayer/models/prayer_name.dart';

class PrayerCountdownState {
  const PrayerCountdownState({
    required this.remaining,
    required this.formatted,
    required this.label,
    required this.nextPrayer,
    required this.currentPrayer,
  });

  final Duration remaining;
  final String formatted;
  final String label;
  final PrayerName nextPrayer;
  final PrayerName currentPrayer;
}
