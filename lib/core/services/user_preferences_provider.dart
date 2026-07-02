import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/settings/models/notification_settings_model.dart';
import 'package:nimazapp/db/adhan/adhan_tone.dart';
import 'package:nimazapp/db/settings/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keyRememberMe = 'remember_me';
const _keyPrayerReminders = 'prayer_reminders';
const _keyAdhanSound = 'adhan_sound';
const _keyAdhanAllPrayers = 'adhan_all_prayers';
const _keyPrePrayerMinutes = 'pre_prayer_minutes';
const _keyFocusMode = 'focus_mode';
const _keyMosqueMode = 'mosque_mode';
const _keyStreakMilestones = 'streak_milestones';
const _keyAdhanTone = 'adhan_tone';
const _keyDhikrCount = 'dhikr_count';

class UserPreferences {
  const UserPreferences({
    this.rememberMe = true,
    this.prayerReminders = true,
    this.adhanSound = true,
    this.adhanAllPrayers = false,
    this.prePrayerReminderMinutes = 10,
    this.focusMode = false,
    this.mosqueMode = false,
    this.streakMilestones = true,
    this.adhanTone = 'default',
    this.dhikrCount = 0,
  });

  final bool rememberMe;
  final bool prayerReminders;
  final bool adhanSound;
  final bool adhanAllPrayers;
  final int prePrayerReminderMinutes;
  final bool focusMode;
  final bool mosqueMode;
  final bool streakMilestones;
  final String adhanTone;
  final int dhikrCount;

  AdhanTone get adhanToneEnum => AdhanTone.fromId(adhanTone);

  UserPreferences copyWith({
    bool? rememberMe,
    bool? prayerReminders,
    bool? adhanSound,
    bool? adhanAllPrayers,
    int? prePrayerReminderMinutes,
    bool? focusMode,
    bool? mosqueMode,
    bool? streakMilestones,
    String? adhanTone,
    int? dhikrCount,
  }) {
    return UserPreferences(
      rememberMe: rememberMe ?? this.rememberMe,
      prayerReminders: prayerReminders ?? this.prayerReminders,
      adhanSound: adhanSound ?? this.adhanSound,
      adhanAllPrayers: adhanAllPrayers ?? this.adhanAllPrayers,
      prePrayerReminderMinutes:
          prePrayerReminderMinutes ?? this.prePrayerReminderMinutes,
      focusMode: focusMode ?? this.focusMode,
      mosqueMode: mosqueMode ?? this.mosqueMode,
      streakMilestones: streakMilestones ?? this.streakMilestones,
      adhanTone: adhanTone ?? this.adhanTone,
      dhikrCount: dhikrCount ?? this.dhikrCount,
    );
  }
}

class UserPreferencesNotifier extends StateNotifier<UserPreferences> {
  UserPreferencesNotifier() : super(const UserPreferences()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = UserPreferences(
      rememberMe: prefs.getBool(_keyRememberMe) ?? true,
      prayerReminders: prefs.getBool(_keyPrayerReminders) ?? true,
      adhanSound: prefs.getBool(_keyAdhanSound) ?? true,
      adhanAllPrayers: prefs.getBool(_keyAdhanAllPrayers) ?? false,
      prePrayerReminderMinutes: prefs.getInt(_keyPrePrayerMinutes) ?? 10,
      focusMode: prefs.getBool(_keyFocusMode) ?? false,
      mosqueMode: prefs.getBool(_keyMosqueMode) ?? false,
      streakMilestones: prefs.getBool(_keyStreakMilestones) ?? true,
      adhanTone: prefs.getString(_keyAdhanTone) ?? 'default',
      dhikrCount: prefs.getInt(_keyDhikrCount) ?? 0,
    );
  }

  Future<void> setRememberMe(bool value) async {
    state = state.copyWith(rememberMe: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, value);
  }

  Future<void> _syncNotificationCloud() async {
    if (!SupabaseService.hasSession) return;
    await const SettingsRepository().upsertNotificationSettings(
      prayerReminders: state.prayerReminders,
      adhanSound: state.adhanSound,
      adhanAllPrayers: state.adhanAllPrayers,
      prePrayerMinutes: state.prePrayerReminderMinutes,
      focusAlerts: state.focusMode,
      streakMilestones: state.streakMilestones,
      adhanTone: state.adhanTone,
    );
  }

  Future<void> setAdhanTone(String toneId) async {
    state = state.copyWith(adhanTone: toneId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAdhanTone, toneId);
    await _syncNotificationCloud();
  }

  Future<void> setPrayerReminders(bool value) async {
    state = state.copyWith(prayerReminders: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPrayerReminders, value);
    await _syncNotificationCloud();
  }

  Future<void> setAdhanSound(bool value) async {
    state = state.copyWith(adhanSound: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAdhanSound, value);
    await _syncNotificationCloud();
  }

  Future<void> setAdhanAllPrayers(bool value) async {
    state = state.copyWith(adhanAllPrayers: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAdhanAllPrayers, value);
    await _syncNotificationCloud();
  }

  Future<void> setPrePrayerReminderMinutes(int minutes) async {
    state = state.copyWith(prePrayerReminderMinutes: minutes);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPrePrayerMinutes, minutes);
    await _syncNotificationCloud();
  }

  Future<void> setFocusMode(bool value) async {
    state = state.copyWith(focusMode: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFocusMode, value);
    await _syncNotificationCloud();
  }

  Future<void> setMosqueMode(bool value) async {
    state = state.copyWith(mosqueMode: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMosqueMode, value);
  }

  Future<void> setStreakMilestones(bool value) async {
    state = state.copyWith(streakMilestones: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyStreakMilestones, value);
    await _syncNotificationCloud();
  }

  Future<void> incrementDhikr() async {
    final next = state.dhikrCount + 1;
    state = state.copyWith(dhikrCount: next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDhikrCount, next);
  }

  Future<void> resetDhikr() async {
    state = state.copyWith(dhikrCount: 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDhikrCount, 0);
  }

  Future<void> applyFromCloud(NotificationSettingsModel cloud) async {
    final prefs = await SharedPreferences.getInstance();
    state = UserPreferences(
      rememberMe: prefs.getBool(_keyRememberMe) ?? true,
      prayerReminders: cloud.prayerReminders,
      adhanSound: cloud.adhanSound,
      adhanAllPrayers: cloud.adhanAllPrayers,
      prePrayerReminderMinutes: cloud.prePrayerMinutes,
      focusMode: cloud.focusAlerts,
      mosqueMode: state.mosqueMode,
      streakMilestones: cloud.streakMilestones,
      adhanTone: cloud.adhanTone,
      dhikrCount: state.dhikrCount,
    );
    await prefs.setBool(_keyPrayerReminders, cloud.prayerReminders);
    await prefs.setBool(_keyAdhanSound, cloud.adhanSound);
    await prefs.setBool(_keyAdhanAllPrayers, cloud.adhanAllPrayers);
    await prefs.setInt(_keyPrePrayerMinutes, cloud.prePrayerMinutes);
    await prefs.setBool(_keyFocusMode, cloud.focusAlerts);
    await prefs.setBool(_keyStreakMilestones, cloud.streakMilestones);
    await prefs.setString(_keyAdhanTone, cloud.adhanTone);
  }
}

final userPreferencesProvider =
    StateNotifierProvider<UserPreferencesNotifier, UserPreferences>((ref) {
  return UserPreferencesNotifier();
});
