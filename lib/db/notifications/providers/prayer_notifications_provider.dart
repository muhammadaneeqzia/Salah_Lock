import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/db/notifications/prayer_notification_scheduler.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';

final prayerNotificationSchedulerProvider =
    Provider<PrayerNotificationScheduler>((ref) {
  return const PrayerNotificationScheduler();
});

/// Keeps local adhan/reminder notifications in sync with prayer times + prefs.
final prayerNotificationsSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(prayerNotificationSchedulerProvider);

  Future<void> run() async {
    final timings = ref.read(prayerTimingsProvider);
    final prefs = ref.read(userPreferencesProvider);
    final label = ref.read(prayerControllerProvider).locationLabel;
    await scheduler.sync(
      timings: timings,
      prefs: prefs,
      locationLabel: label,
    );
  }

  ref.listen(prayerTimingsProvider, (_, next) => run());
  ref.listen(
    userPreferencesProvider,
    (_, _) => run(),
  );
  ref.listen(prayerControllerProvider.select((s) => s.locationLabel), (_, _) {
    run();
  });

  Future.microtask(run);
});
