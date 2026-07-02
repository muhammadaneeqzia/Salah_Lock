import 'package:nimazapp/db/core/supabase_service.dart';

class StreakDayModel {
  const StreakDayModel({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  bool get allDone => total > 0 && completed >= total;
}

class StreaksRepository {
  const StreaksRepository();

  String? get _userId => SupabaseService.currentUser?.id;

  Future<List<StreakDayModel>> fetchMonthDays({int days = 28}) async {
    final userId = _userId;
    if (userId == null) return [];

    final end = DateTime.now();
    final start = end.subtract(Duration(days: days - 1));
    final startIso =
        '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';

    final rows = await SupabaseService.client
        .from('user_prayer_logs')
        .select('prayer_date, status')
        .eq('user_id', userId)
        .gte('prayer_date', startIso);

    final byDate = <String, List<String>>{};
    for (final row in rows as List) {
      final map = row as Map<String, dynamic>;
      final date = map['prayer_date'] as String;
      byDate.putIfAbsent(date, () => []).add(map['status'] as String? ?? '');
    }

    final result = <StreakDayModel>[];
    for (var i = 0; i < days; i++) {
      final d = start.add(Duration(days: i));
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final statuses = byDate[key] ?? [];
      final completed =
          statuses.where((s) => s == 'completed').length;
      result.add(
        StreakDayModel(
          date: d,
          completed: completed,
          total: statuses.isEmpty ? 5 : statuses.length,
        ),
      );
    }
    return result;
  }
}
