import 'package:hive_flutter/hive_flutter.dart';
import 'package:nimazapp/db/prayer/cache/prayer_cache_service.dart';

abstract final class PrayerHiveService {
  static PrayerCacheService? _cache;

  static Future<void> initialize() async {
    await Hive.initFlutter();
    _cache = PrayerCacheService();
    await _cache!.init();
  }

  static PrayerCacheService get cache {
    final c = _cache;
    if (c == null) {
      throw StateError(
        'PrayerHiveService not initialized. Call PrayerHiveService.initialize() in main().',
      );
    }
    return c;
  }
}
