import 'package:nimazapp/db/calendar/models/islamic_event_model.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/prayer/api/prayer_dio_client.dart';

class IslamicCalendarRepository {
  IslamicCalendarRepository({PrayerDioClient? client})
      : _client = client ?? PrayerDioClient();

  final PrayerDioClient _client;

  Future<List<IslamicEventModel>> fetchUpcomingFromDb({
    required int hijriMonth,
    required int hijriDay,
    int limit = 8,
  }) async {
    if (!SupabaseService.hasSession) return [];
    final rows = await SupabaseService.client.rpc(
      'get_upcoming_islamic_events',
      params: {
        'p_hijri_month': hijriMonth,
        'p_hijri_day': hijriDay,
        'p_limit': limit,
      },
    );
    return (rows as List)
        .map((e) => IslamicEventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Aladhan public holidays for Hijri year (enriched calendar).
  Future<List<IslamicHolidayApiModel>> fetchHolidaysByHijriYear(int hijriYear) async {
    try {
      final response = await _client.get(
        '/islamicHolidaysByHijriYear/$hijriYear',
      );
      final data = response.data;
      final holidays = data?['data'] as List<dynamic>? ?? [];
      return holidays
          .map(
            (e) => IslamicHolidayApiModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }
}
