abstract final class PrayerApiConstants {
  static const String baseUrl = 'https://api.aladhan.com/v1';

  static const String timingsPath = '/timings';
  static const String calendarPath = '/calendar';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const int defaultCalculationMethod = 1;

  static const Duration cacheMaxAge = Duration(hours: 24);

  static const int locationDistanceFilterMeters = 500;
}
