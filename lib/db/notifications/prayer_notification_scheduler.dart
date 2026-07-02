import 'package:flutter/foundation.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/db/adhan/adhan_tone.dart';
import 'package:nimazapp/db/notifications/prayer_notification_service.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

/// Schedules today's adhan + pre-prayer notifications from location-based times.
class PrayerNotificationScheduler {
  const PrayerNotificationScheduler();

  static int adhanId(PrayerName name) => 100 + name.index;
  static int reminderId(PrayerName name) => 200 + name.index;

  Future<void> sync({
    required PrayerTimingsModel? timings,
    required UserPreferences prefs,
    required String locationLabel,
  }) async {
    if (kIsWeb) return;

    final service = PrayerNotificationService.instance;
    await service.initialize();
    await service.cancelAll();

    if (timings == null || !prefs.prayerReminders) return;

    await service.requestPermission();

    final dateTimes = PrayerTimeParser.salatDateTimes(timings);
    final label = locationLabel.isNotEmpty ? locationLabel : 'your location';

    for (final name in PrayerName.salatSequence) {
      final at = dateTimes[name];
      if (at == null) continue;

      final tone = prefs.adhanToneEnum;
      final playSound = prefs.adhanSound &&
          tone != AdhanTone.silent &&
          (prefs.adhanAllPrayers ||
              name == PrayerName.fajr ||
              name == PrayerName.maghrib);

      await service.scheduleAdhan(
        id: adhanId(name),
        prayerName: name.apiKey,
        at: at,
        locationLabel: label,
        playAdhanSound: playSound,
        tone: tone,
      );

      if (prefs.prePrayerReminderMinutes > 0) {
        final before = at.subtract(
          Duration(minutes: prefs.prePrayerReminderMinutes),
        );
        await service.scheduleReminder(
          id: reminderId(name),
          prayerName: name.apiKey,
          at: before,
          minutesBefore: prefs.prePrayerReminderMinutes,
          locationLabel: label,
        );
      }
    }
  }
}
