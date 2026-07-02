class UserPrayerLogModel {
  const UserPrayerLogModel({
    required this.id,
    required this.userId,
    required this.prayerName,
    required this.prayerDate,
    required this.status,
    this.completedAt,
    this.onTime = true,
  });

  final String id;
  final String userId;
  final String prayerName;
  final DateTime prayerDate;
  final String status;
  final DateTime? completedAt;
  final bool onTime;

  bool get isCompleted => status == 'completed';
  bool get isActive => status == 'active';

  factory UserPrayerLogModel.fromJson(Map<String, dynamic> json) {
    return UserPrayerLogModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      prayerName: json['prayer_name'] as String,
      prayerDate: DateTime.parse(json['prayer_date'] as String),
      status: json['status'] as String? ?? 'pending',
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      onTime: json['on_time'] as bool? ?? true,
    );
  }
}
