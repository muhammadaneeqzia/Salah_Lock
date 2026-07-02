class NotificationSettingsModel {
  const NotificationSettingsModel({
    this.prayerReminders = true,
    this.adhanSound = true,
    this.adhanAllPrayers = false,
    this.prePrayerMinutes = 10,
    this.focusAlerts = false,
    this.streakMilestones = true,
    this.adhanTone = 'default',
  });

  final bool prayerReminders;
  final bool adhanSound;
  final bool adhanAllPrayers;
  final int prePrayerMinutes;
  final bool focusAlerts;
  final bool streakMilestones;
  final String adhanTone;

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      prayerReminders: json['prayer_reminders'] as bool? ?? true,
      adhanSound: json['adhan_sound'] as bool? ?? true,
      adhanAllPrayers: json['adhan_all_prayers'] as bool? ?? false,
      prePrayerMinutes: (json['pre_prayer_minutes'] as num?)?.toInt() ?? 10,
      focusAlerts: json['focus_alerts'] as bool? ?? false,
      streakMilestones: json['streak_milestones'] as bool? ?? true,
      adhanTone: json['adhan_tone'] as String? ?? 'default',
    );
  }
}
