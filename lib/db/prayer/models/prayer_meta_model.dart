class PrayerMetaModel {
  const PrayerMetaModel({
    this.timezone,
    this.latitude,
    this.longitude,
    this.method,
  });

  final String? timezone;
  final double? latitude;
  final double? longitude;
  final Map<String, dynamic>? method;

  factory PrayerMetaModel.fromJson(Map<String, dynamic> json) {
    return PrayerMetaModel(
      timezone: json['timezone'] as String?,
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      method: json['method'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'timezone': timezone,
        'latitude': latitude,
        'longitude': longitude,
        'method': method,
      };

  static double? _parseDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
