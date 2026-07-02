import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';

class PrayerCalendarDayModel {
  const PrayerCalendarDayModel({
    required this.day,
    required this.timings,
  });

  final PrayerTimingsModel timings;
  final int day;

  factory PrayerCalendarDayModel.fromJson(Map<String, dynamic> json) {
    final date = json['date'] as Map<String, dynamic>? ?? {};
    final gregorian = date['gregorian'] as Map<String, dynamic>? ?? {};
    final day = int.tryParse(gregorian['day']?.toString() ?? '') ?? 0;

    return PrayerCalendarDayModel(
      day: day,
      timings: PrayerTimingsModel.fromJson({'data': json}),
    );
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        'timings': timings.toJson(),
      };
}

class PrayerCalendarModel {
  const PrayerCalendarModel({
    required this.month,
    required this.year,
    required this.days,
    required this.latitude,
    required this.longitude,
    required this.calculationMethod,
  });

  final int month;
  final int year;
  final double latitude;
  final double longitude;
  final int calculationMethod;
  final List<PrayerCalendarDayModel> days;

  factory PrayerCalendarModel.fromApiJson(
    Map<String, dynamic> json, {
    required int month,
    required int year,
    required double latitude,
    required double longitude,
    required int calculationMethod,
  }) {
    final data = json['data'] as List<dynamic>? ?? [];
    final days = data
        .map((e) => PrayerCalendarDayModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return PrayerCalendarModel(
      month: month,
      year: year,
      latitude: latitude,
      longitude: longitude,
      calculationMethod: calculationMethod,
      days: days,
    );
  }

  factory PrayerCalendarModel.fromCacheJson(Map<String, dynamic> json) {
    final daysRaw = json['days'] as List<dynamic>? ?? [];
    return PrayerCalendarModel(
      month: json['month'] as int,
      year: json['year'] as int,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      calculationMethod: json['calculationMethod'] as int,
      days: daysRaw
          .map(
            (e) => PrayerCalendarDayModel(
              day: (e as Map<String, dynamic>)['day'] as int,
              timings: PrayerTimingsModel.fromJson(
                e['timings'] as Map<String, dynamic>? ?? e,
              ),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'month': month,
        'year': year,
        'latitude': latitude,
        'longitude': longitude,
        'calculationMethod': calculationMethod,
        'days': days.map((d) => d.toJson()).toList(),
      };
}
