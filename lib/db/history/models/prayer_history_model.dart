class PrayerHistoryDay {
  const PrayerHistoryDay({
    required this.date,
    required this.completed,
    required this.total,
    required this.prayers,
  });

  final String date;
  final int completed;
  final int total;
  final List<PrayerHistoryEntry> prayers;

  double get rate => total > 0 ? completed / total : 0;

  factory PrayerHistoryDay.fromJson(Map<String, dynamic> json) {
    final prayersRaw = json['prayers'] as List<dynamic>? ?? [];
    return PrayerHistoryDay(
      date: json['date']?.toString() ?? '',
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 5,
      prayers: prayersRaw
          .map(
            (e) => PrayerHistoryEntry.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}

class PrayerHistoryEntry {
  const PrayerHistoryEntry({
    required this.name,
    required this.status,
    required this.onTime,
    this.completedAt,
  });

  final String name;
  final String status;
  final bool onTime;
  final DateTime? completedAt;

  bool get isCompleted => status == 'completed';

  factory PrayerHistoryEntry.fromJson(Map<String, dynamic> json) {
    final at = json['completed_at'];
    return PrayerHistoryEntry(
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      onTime: json['on_time'] as bool? ?? true,
      completedAt: at != null ? DateTime.tryParse(at.toString()) : null,
    );
  }
}

class PrayerHistoryModel {
  const PrayerHistoryModel({
    required this.fromDate,
    required this.days,
  });

  final String fromDate;
  final List<PrayerHistoryDay> days;

  int get totalCompleted =>
      days.fold(0, (sum, d) => sum + d.completed);

  int get totalSlots => days.fold(0, (sum, d) => sum + d.total);

  factory PrayerHistoryModel.fromJson(Map<String, dynamic> json) {
    final daysRaw = json['days'];
    final list = daysRaw is List
        ? daysRaw
            .map(
              (e) => PrayerHistoryDay.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList()
        : <PrayerHistoryDay>[];

    return PrayerHistoryModel(
      fromDate: json['from_date']?.toString() ?? '',
      days: list,
    );
  }
}
