import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/history/models/prayer_history_model.dart';

class PrayerHistoryRepository {
  const PrayerHistoryRepository();

  Future<PrayerHistoryModel> fetchHistory({int days = 30}) async {
    final result = await SupabaseService.client.rpc(
      'get_prayer_history',
      params: {'p_days': days},
    );
    return PrayerHistoryModel.fromJson(
      Map<String, dynamic>.from(result as Map),
    );
  }
}
