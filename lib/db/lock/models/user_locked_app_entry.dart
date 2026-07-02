class UserLockedAppEntry {
  const UserLockedAppEntry({
    required this.id,
    required this.appName,
    required this.packageName,
    required this.isActive,
  });

  final String id;
  final String appName;
  final String packageName;
  final bool isActive;

  factory UserLockedAppEntry.fromJson(Map<String, dynamic> json) {
    return UserLockedAppEntry(
      id: json['id'] as String,
      appName: json['app_name'] as String,
      packageName: json['package_name'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}
