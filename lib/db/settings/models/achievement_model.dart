class AchievementModel {
  const AchievementModel({
    required this.id,
    required this.badgeKey,
    required this.title,
    required this.earnedAt,
  });

  final String id;
  final String badgeKey;
  final String title;
  final DateTime earnedAt;

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['id'] as String,
      badgeKey: json['badge_key'] as String,
      title: json['title'] as String? ?? '',
      earnedAt: DateTime.parse(json['earned_at'] as String),
    );
  }
}
