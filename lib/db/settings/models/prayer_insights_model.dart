class PrayerInsightsModel {
  const PrayerInsightsModel({
    this.days = 30,
    this.totalSlots = 0,
    this.completed = 0,
    this.onTime = 0,
    this.completionRate = 0,
    this.onTimeRate = 0,
    this.streakCount = 0,
    this.daily = const [],
  });

  final int days;
  final int totalSlots;
  final int completed;
  final int onTime;
  final double completionRate;
  final double onTimeRate;
  final int streakCount;
  final List<DailyInsightDay> daily;

  int get completionPercent => (completionRate * 100).round();
  int get onTimePercent => (onTimeRate * 100).round();

  factory PrayerInsightsModel.fromJson(Map<String, dynamic> json) {
    final dailyRaw = json['daily'];
    final dailyList = dailyRaw is List
        ? dailyRaw
            .map(
              (e) => DailyInsightDay.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList()
        : <DailyInsightDay>[];

    return PrayerInsightsModel(
      days: (json['days'] as num?)?.toInt() ?? 30,
      totalSlots: (json['total_slots'] as num?)?.toInt() ?? 0,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      onTime: (json['on_time'] as num?)?.toInt() ?? 0,
      completionRate: (json['completion_rate'] as num?)?.toDouble() ?? 0,
      onTimeRate: (json['on_time_rate'] as num?)?.toDouble() ?? 0,
      streakCount: (json['streak_count'] as num?)?.toInt() ?? 0,
      daily: dailyList,
    );
  }
}

class DailyInsightDay {
  const DailyInsightDay({
    required this.date,
    required this.completed,
    required this.total,
  });

  final String date;
  final int completed;
  final int total;

  double get rate => total > 0 ? completed / total : 0;

  factory DailyInsightDay.fromJson(Map<String, dynamic> json) {
    return DailyInsightDay(
      date: json['date']?.toString() ?? '',
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 5,
    );
  }
}
