import 'package:hive_flutter/hive_flutter.dart';
import 'package:nimazapp/db/prayer/api/prayer_api_exception.dart';
import 'package:nimazapp/db/prayer/constants/prayer_api_constants.dart';
import 'package:nimazapp/db/prayer/models/prayer_calendar_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';

abstract final class PrayerCacheKeys {
  static const String boxName = 'prayer_cache_v1';
  static const String lastDailyFetch = 'last_daily_fetch_ms';
}

class PrayerCacheService {
  Box<dynamic>? _box;

  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    _box = await Hive.openBox<dynamic>(PrayerCacheKeys.boxName);
  }

  Box<dynamic> get box {
    final b = _box;
    if (b == null || !b.isOpen) {
      throw StateError('PrayerCacheService not initialized. Call init() first.');
    }
    return b;
  }

  String _dailyKey(double lat, double lng, int method, String dateKey) =>
      'daily_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}_${method}_$dateKey';

  String _calendarKey(
    double lat,
    double lng,
    int method,
    int month,
    int year,
  ) =>
      'calendar_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}_${method}_${month}_$year';

  static String dateKeyFor(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';

  Future<void> saveDailyTimings({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    required PrayerTimingsModel timings,
    DateTime? fetchedAt,
  }) async {
    final now = fetchedAt ?? DateTime.now();
    final key = _dailyKey(
      latitude,
      longitude,
      calculationMethod,
      dateKeyFor(now),
    );
    await box.put(key, timings.toJson());
    await box.put(PrayerCacheKeys.lastDailyFetch, now.millisecondsSinceEpoch);
  }

  PrayerTimingsModel? readDailyTimings({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    DateTime? forDate,
  }) {
    final date = forDate ?? DateTime.now();
    final key = _dailyKey(
      latitude,
      longitude,
      calculationMethod,
      dateKeyFor(date),
    );
    final raw = box.get(key);
    if (raw is! Map) return null;
    try {
      return PrayerTimingsModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveMonthlyCalendar(PrayerCalendarModel calendar) async {
    final key = _calendarKey(
      calendar.latitude,
      calendar.longitude,
      calendar.calculationMethod,
      calendar.month,
      calendar.year,
    );
    await box.put(key, calendar.toJson());
  }

  PrayerCalendarModel? readMonthlyCalendar({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    required int month,
    required int year,
  }) {
    final key = _calendarKey(latitude, longitude, calculationMethod, month, year);
    final raw = box.get(key);
    if (raw is! Map) return null;
    try {
      return PrayerCalendarModel.fromCacheJson(
        Map<String, dynamic>.from(raw),
      );
    } catch (_) {
      return null;
    }
  }

  DateTime? get lastDailyFetch {
    final ms = box.get(PrayerCacheKeys.lastDailyFetch);
    if (ms is int) return DateTime.fromMillisecondsSinceEpoch(ms);
    return null;
  }

  bool shouldRefreshDaily({DateTime? now}) {
    final last = lastDailyFetch;
    if (last == null) return true;
    final current = now ?? DateTime.now();
    return current.difference(last) >= PrayerApiConstants.cacheMaxAge;
  }

  PrayerTimingsModel requireDailyOrThrow({
    required double latitude,
    required double longitude,
    required int calculationMethod,
  }) {
    final cached = readDailyTimings(
      latitude: latitude,
      longitude: longitude,
      calculationMethod: calculationMethod,
    );
    if (cached == null) {
      throw const PrayerApiException(
        'No cached prayer timings available offline.',
        type: PrayerApiFailureType.emptyCache,
      );
    }
    return cached;
  }
}
