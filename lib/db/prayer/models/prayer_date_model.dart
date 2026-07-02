class PrayerDateModel {
  const PrayerDateModel({
    this.readable,
    this.timestamp,
    this.hijri,
    this.gregorian,
  });

  final String? readable;
  final String? timestamp;
  final Map<String, dynamic>? hijri;
  final Map<String, dynamic>? gregorian;

  factory PrayerDateModel.fromJson(Map<String, dynamic> json) {
    return PrayerDateModel(
      readable: json['readable'] as String?,
      timestamp: json['timestamp'] as String?,
      hijri: json['hijri'] as Map<String, dynamic>?,
      gregorian: json['gregorian'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'readable': readable,
        'timestamp': timestamp,
        'hijri': hijri,
        'gregorian': gregorian,
      };
}
