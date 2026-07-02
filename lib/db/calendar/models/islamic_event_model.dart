class IslamicEventModel {
  const IslamicEventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.hijriMonth,
    required this.hijriDay,
    required this.category,
    required this.isMajor,
  });

  final String id;
  final String title;
  final String description;
  final int hijriMonth;
  final int hijriDay;
  final String category;
  final bool isMajor;

  factory IslamicEventModel.fromJson(Map<String, dynamic> json) {
    return IslamicEventModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      hijriMonth: (json['hijri_month'] as num?)?.toInt() ?? 1,
      hijriDay: (json['hijri_day'] as num?)?.toInt() ?? 1,
      category: json['category'] as String? ?? 'occasion',
      isMajor: json['is_major'] as bool? ?? false,
    );
  }

  String get hijriLabel => '$hijriDay · month $hijriMonth AH';
}

class IslamicHolidayApiModel {
  const IslamicHolidayApiModel({
    required this.name,
    required this.hijriDate,
    required this.gregorianDate,
  });

  final String name;
  final String hijriDate;
  final String gregorianDate;

  factory IslamicHolidayApiModel.fromJson(Map<String, dynamic> json) {
    final hijri = json['hijri'] as Map<String, dynamic>? ?? {};
    final greg = json['gregorian'] as Map<String, dynamic>? ?? {};
    return IslamicHolidayApiModel(
      name: json['name'] as String? ?? '',
      hijriDate: '${hijri['date'] ?? ''}',
      gregorianDate: '${greg['date'] ?? ''}',
    );
  }
}
