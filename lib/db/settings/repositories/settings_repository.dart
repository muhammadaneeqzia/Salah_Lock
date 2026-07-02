import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/settings/models/achievement_model.dart';
import 'package:nimazapp/db/settings/models/notification_settings_model.dart';
import 'package:nimazapp/db/settings/models/prayer_insights_model.dart';

class SettingsRepository {
  const SettingsRepository();

  Future<NotificationSettingsModel?> fetchNotificationSettings() async {
    if (!SupabaseService.hasSession) return null;
    final row = await SupabaseService.client
        .from('user_notification_settings')
        .select()
        .maybeSingle();
    if (row == null) return null;
    return NotificationSettingsModel.fromJson(row);
  }

  Future<void> upsertNotificationSettings({
    required bool prayerReminders,
    required bool adhanSound,
    required bool adhanAllPrayers,
    required int prePrayerMinutes,
    required bool focusAlerts,
    required bool streakMilestones,
    String adhanTone = 'default',
  }) async {
    if (!SupabaseService.hasSession) return;
    await SupabaseService.client.rpc('upsert_notification_settings', params: {
      'p_prayer_reminders': prayerReminders,
      'p_adhan_sound': adhanSound,
      'p_adhan_all_prayers': adhanAllPrayers,
      'p_pre_prayer_minutes': prePrayerMinutes,
      'p_focus_alerts': focusAlerts,
      'p_streak_milestones': streakMilestones,
      'p_adhan_tone': adhanTone,
    });
  }

  Future<void> updatePrayerPreferences({
    int? asrJuristic,
    int? iqamahOffset,
    bool? mosqueMode,
  }) async {
    if (!SupabaseService.hasSession) return;
    await SupabaseService.client.rpc('update_prayer_preferences', params: {
      'p_asr_juristic': asrJuristic,
      'p_iqamah_offset': iqamahOffset,
      'p_mosque_mode': mosqueMode,
    });
  }

  Future<PrayerInsightsModel> fetchPrayerInsights({int days = 30}) async {
    final result = await SupabaseService.client.rpc(
      'get_prayer_insights',
      params: {'p_days': days},
    );
    return PrayerInsightsModel.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }

  Future<List<AchievementModel>> fetchAchievements() async {
    if (!SupabaseService.hasSession) return [];
    final rows = await SupabaseService.client
        .from('user_achievements')
        .select()
        .order('earned_at', ascending: false);
    return (rows as List)
        .map((e) => AchievementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> recalculateStreak() async {
    final result = await SupabaseService.client.rpc('recalculate_user_streak');
    return (result as num?)?.toInt() ?? 0;
  }
}
