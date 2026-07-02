import 'package:nimazapp/db/home/models/home_dashboard_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_slot_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

class PrayerLockWindow {
  const PrayerLockWindow({
    this.isInWindow = false,
    this.currentPrayer,
    this.isCompleted = false,
    this.prayerStart,
    this.prayerEnd,
  });

  final bool isInWindow;
  final PrayerName? currentPrayer;
  final bool isCompleted;
  final DateTime? prayerStart;
  final DateTime? prayerEnd;

  static PrayerLockWindow evaluate({
    required PrayerTimingsModel? timings,
    required PrayerSlotModel? slot,
    required HomeDashboardModel dashboard,
    DateTime? now,
  }) {
    if (timings == null || slot == null) {
      return const PrayerLockWindow(isInWindow: false, isCompleted: false);
    }

    final current = now ?? DateTime.now();
    final raw = timings.timeFor(slot.currentPrayer);
    if (raw == null) {
      return const PrayerLockWindow(isInWindow: false, isCompleted: false);
    }

    final start = PrayerTimeParser.parseOnDate(raw, current);
    final end = slot.nextPrayerAt;
    final inWindow =
        !current.isBefore(start) && current.isBefore(end);

    final log = dashboard.logFor(slot.currentPrayer.apiKey);
    final completed = log?.isCompleted ?? false;

    return PrayerLockWindow(
      isInWindow: inWindow && !completed,
      currentPrayer: slot.currentPrayer,
      isCompleted: completed,
      prayerStart: start,
      prayerEnd: end,
    );
  }
}
