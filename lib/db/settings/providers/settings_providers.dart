import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/services/user_preferences_provider.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/settings/models/achievement_model.dart';
import 'package:nimazapp/db/settings/models/prayer_insights_model.dart';
import 'package:nimazapp/db/settings/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return const SettingsRepository();
});

final prayerInsightsProvider =
    FutureProvider.autoDispose<PrayerInsightsModel>((ref) async {
  return ref.read(settingsRepositoryProvider).fetchPrayerInsights(days: 30);
});

final achievementsProvider =
    FutureProvider.autoDispose<List<AchievementModel>>((ref) async {
  return ref.read(settingsRepositoryProvider).fetchAchievements();
});

/// Pull cloud notification prefs → local, and push local changes to Supabase.
final settingsSyncProvider = Provider<void>((ref) {
  Future<void> pullFromCloud() async {
    final cloud = await ref.read(settingsRepositoryProvider).fetchNotificationSettings();
    if (cloud == null) return;
    final notifier = ref.read(userPreferencesProvider.notifier);
    await notifier.applyFromCloud(cloud);
  }

  Future.microtask(() async {
    await pullFromCloud();
    await ref.read(settingsRepositoryProvider).recalculateStreak();
    await ref.read(userProfileProvider.notifier).syncFromSupabase();
  });
});
