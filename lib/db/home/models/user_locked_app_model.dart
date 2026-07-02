class UserLockedAppModel {
  const UserLockedAppModel({
    required this.id,
    required this.userId,
    required this.appName,
    required this.isActive,
    required this.lockedSince,
  });

  final String id;
  final String userId;
  final String appName;
  final bool isActive;
  final DateTime lockedSince;

  factory UserLockedAppModel.fromJson(Map<String, dynamic> json) {
    return UserLockedAppModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      appName: json['app_name'] as String,
      isActive: json['is_active'] as bool? ?? true,
      lockedSince: DateTime.parse(json['locked_since'] as String),
    );
  }
}
