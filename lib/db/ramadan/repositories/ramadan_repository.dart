import 'package:nimazapp/db/core/supabase_service.dart';

class RamadanStats {
  const RamadanStats({required this.fastingDays, required this.fromDate});

  final int fastingDays;
  final String fromDate;

  factory RamadanStats.fromJson(Map<String, dynamic> json) {
    return RamadanStats(
      fastingDays: (json['fasting_days'] as num?)?.toInt() ?? 0,
      fromDate: json['from_date']?.toString() ?? '',
    );
  }
}

class RamadanRepository {
  const RamadanRepository();

  Future<bool> toggleToday({DateTime? date}) async {
    final d = date ?? DateTime.now();
    final iso =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final result = await SupabaseService.client.rpc(
      'toggle_fasting_day',
      params: {'p_date': iso},
    );
    return result == true;
  }

  Future<bool> isFastedToday() async {
    if (!SupabaseService.hasSession) return false;
    final d = DateTime.now();
    final iso =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final row = await SupabaseService.client
        .from('user_fasting_logs')
        .select()
        .eq('fast_date', iso)
        .eq('completed', true)
        .maybeSingle();
    return row != null;
  }

  Future<RamadanStats> fetchStats({int days = 30}) async {
    final result = await SupabaseService.client.rpc(
      'get_ramadan_fasting_stats',
      params: {'p_days': days},
    );
    return RamadanStats.fromJson(Map<String, dynamic>.from(result as Map));
  }

  Stream<List<Map<String, dynamic>>> watchFasting() {
    if (!SupabaseService.hasSession) return const Stream.empty();
    return SupabaseService.client
        .from('user_fasting_logs')
        .stream(primaryKey: ['id']);
  }
}
