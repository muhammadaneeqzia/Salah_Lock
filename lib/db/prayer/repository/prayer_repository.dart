import 'package:nimazapp/db/prayer/api/prayer_api_exception.dart';
import 'package:nimazapp/db/prayer/api/prayer_api_service.dart';
import 'package:nimazapp/db/prayer/cache/prayer_cache_service.dart';
import 'package:nimazapp/db/prayer/location/prayer_location_service.dart';
import 'package:nimazapp/db/prayer/models/prayer_calendar_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';

class PrayerRepository {
  const PrayerRepository({
    required PrayerApiService api,
    required PrayerCacheService cache,
    required PrayerLocationService location,
  })  : _api = api,
        _cache = cache,
        _location = location;

  final PrayerApiService _api;
  final PrayerCacheService _cache;
  final PrayerLocationService _location;

  PrayerLocationService get location => _location;

  Future<PrayerTimingsModel> getDailyPrayerTimes({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    int asrSchool = 0,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && !_cache.shouldRefreshDaily()) {
      final cached = _cache.readDailyTimings(
        latitude: latitude,
        longitude: longitude,
        calculationMethod: calculationMethod,
      );
      if (cached != null) return cached;
    }

    try {
      final timings = await _api.getDailyPrayerTimes(
        latitude: latitude,
        longitude: longitude,
        calculationMethod: calculationMethod,
        asrSchool: asrSchool,
      );
      await _cache.saveDailyTimings(
        latitude: latitude,
        longitude: longitude,
        calculationMethod: calculationMethod,
        timings: timings,
      );
      return timings;
    } on PrayerApiException catch (e) {
      if (e.type == PrayerApiFailureType.network ||
          e.type == PrayerApiFailureType.timeout) {
        final cached = _cache.readDailyTimings(
          latitude: latitude,
          longitude: longitude,
          calculationMethod: calculationMethod,
        );
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  Future<PrayerCalendarModel> getMonthlyPrayerCalendar({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    required int month,
    required int year,
    int asrSchool = 0,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _cache.readMonthlyCalendar(
        latitude: latitude,
        longitude: longitude,
        calculationMethod: calculationMethod,
        month: month,
        year: year,
      );
      if (cached != null) return cached;
    }

    try {
      final calendar = await _api.getMonthlyPrayerCalendar(
        latitude: latitude,
        longitude: longitude,
        calculationMethod: calculationMethod,
        month: month,
        year: year,
        asrSchool: asrSchool,
      );
      await _cache.saveMonthlyCalendar(calendar);
      return calendar;
    } on PrayerApiException catch (e) {
      if (e.type == PrayerApiFailureType.network ||
          e.type == PrayerApiFailureType.timeout) {
        final cached = _cache.readMonthlyCalendar(
          latitude: latitude,
          longitude: longitude,
          calculationMethod: calculationMethod,
          month: month,
          year: year,
        );
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  Future<PrayerTimingsModel> loadDailyForCoordinates({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    int asrSchool = 0,
    bool forceRefresh = false,
  }) {
    return getDailyPrayerTimes(
      latitude: latitude,
      longitude: longitude,
      calculationMethod: calculationMethod,
      asrSchool: asrSchool,
      forceRefresh: forceRefresh,
    );
  }

  Future<PrayerTimingsModel> loadDailyForCurrentLocation({
    required int calculationMethod,
    bool forceRefresh = false,
  }) async {
    final coords = await _location.getCurrentLocation();
    return loadDailyForCoordinates(
      latitude: coords.latitude,
      longitude: coords.longitude,
      calculationMethod: calculationMethod,
      forceRefresh: forceRefresh,
    );
  }
}
