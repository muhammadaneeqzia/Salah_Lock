class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone = '',
    this.city = '',
    this.avatarUrl,
    this.latitude,
    this.longitude,
    this.prayerCalcMethod = 1,
    this.asrJuristicMethod = 0,
    this.iqamahOffsetMinutes = 0,
    this.mosqueModeEnabled = false,
    this.timezoneName = '',
    this.streakCount = 0,
    this.focusSessionEnabled = false,
  });

  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String city;
  final String? avatarUrl;
  final double? latitude;
  final double? longitude;
  final int prayerCalcMethod;
  final int asrJuristicMethod;
  final int iqamahOffsetMinutes;
  final bool mosqueModeEnabled;
  final String timezoneName;
  final int streakCount;
  final bool focusSessionEnabled;

  String get name => fullName;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      city: json['city'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      prayerCalcMethod: (json['prayer_calc_method'] as num?)?.toInt() ?? 1,
      asrJuristicMethod: (json['asr_juristic_method'] as num?)?.toInt() ?? 0,
      iqamahOffsetMinutes: (json['iqamah_offset_minutes'] as num?)?.toInt() ?? 0,
      mosqueModeEnabled: json['mosque_mode_enabled'] as bool? ?? false,
      timezoneName: json['timezone_name'] as String? ?? '',
      streakCount: (json['streak_count'] as num?)?.toInt() ?? 0,
      focusSessionEnabled: json['focus_session_enabled'] as bool? ?? false,
    );
  }

  static double? _toDouble(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'city': city,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'prayer_calc_method': prayerCalcMethod,
        'asr_juristic_method': asrJuristicMethod,
        'iqamah_offset_minutes': iqamahOffsetMinutes,
        'mosque_mode_enabled': mosqueModeEnabled,
        'timezone_name': timezoneName,
        'streak_count': streakCount,
        'focus_session_enabled': focusSessionEnabled,
      };
}
