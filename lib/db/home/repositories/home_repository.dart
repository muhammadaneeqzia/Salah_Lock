import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/home/models/home_dashboard_model.dart';
import 'package:nimazapp/db/home/models/user_locked_app_model.dart';
import 'package:nimazapp/db/home/models/user_prayer_log_model.dart';

class HomeRepository {
  const HomeRepository();

  String? get _userId => SupabaseService.currentUser?.id;

  String get _todayIso {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> ensureTodayData() async {
    if (_userId == null) return;
    await SupabaseService.client.rpc('ensure_today_prayer_logs');
  }

  Future<HomeDashboardModel> fetchDashboard() async {
    final userId = _userId;
    if (userId == null) {
      return const HomeDashboardModel(isLoading: false);
    }

    await ensureTodayData();

    final results = await Future.wait([
      _fetchPrayerLogs(userId),
      _fetchLockedApps(userId),
      _fetchWeeklyActivity(userId),
      _fetchDailySummary(userId),
      _fetchUserStats(userId),
    ]);

    return HomeDashboardModel(
      prayerLogs: results[0] as List<UserPrayerLogModel>,
      lockedApps: results[1] as List<UserLockedAppModel>,
      weeklyScores: results[2] as List<double>,
      lockedMinutes: results[3] as int,
      streakCount: (results[4] as _UserStats).streakCount,
      focusSessionEnabled: (results[4] as _UserStats).focusEnabled,
      isLoading: false,
    );
  }

  Future<List<UserPrayerLogModel>> _fetchPrayerLogs(String userId) async {
    final rows = await SupabaseService.client
        .from('user_prayer_logs')
        .select()
        .eq('user_id', userId)
        .eq('prayer_date', _todayIso)
        .order('prayer_name');

    return (rows as List)
        .map((e) => UserPrayerLogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserLockedAppModel>> _fetchLockedApps(String userId) async {
    final rows = await SupabaseService.client
        .from('user_locked_apps')
        .select()
        .eq('user_id', userId)
        .eq('is_active', true)
        .order('created_at');

    return (rows as List)
        .map((e) => UserLockedAppModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<double>> _fetchWeeklyActivity(String userId) async {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 6));

    final startIso =
        '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';

    final rows = await SupabaseService.client
        .from('user_weekly_activity')
        .select()
        .eq('user_id', userId)
        .gte('activity_date', startIso)
        .order('activity_date');

    final byDate = <String, double>{};
    for (final row in rows as List) {
      final map = row as Map<String, dynamic>;
      byDate[map['activity_date'] as String] =
          (map['score'] as num).toDouble();
    }

    final scores = <double>[];
    for (var i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      scores.add(byDate[key] ?? 0);
    }
    return scores;
  }

  Future<int> _fetchDailySummary(String userId) async {
    final row = await SupabaseService.client
        .from('user_daily_summary')
        .select('locked_minutes')
        .eq('user_id', userId)
        .eq('summary_date', _todayIso)
        .maybeSingle();

    if (row == null) return 0;
    return (row['locked_minutes'] as num?)?.toInt() ?? 0;
  }

  Future<_UserStats> _fetchUserStats(String userId) async {
    final row = await SupabaseService.client
        .from('users')
        .select('streak_count, focus_session_enabled')
        .eq('id', userId)
        .maybeSingle();

    if (row == null) {
      return const _UserStats(streakCount: 0, focusEnabled: false);
    }
    return _UserStats(
      streakCount: (row['streak_count'] as num?)?.toInt() ?? 0,
      focusEnabled: row['focus_session_enabled'] as bool? ?? false,
    );
  }

  Future<void> syncActivePrayer(String prayerName) async {
    if (_userId == null) return;
    await SupabaseService.client.rpc(
      'sync_active_prayer',
      params: {'p_active_name': prayerName},
    );
  }

  Future<void> completePrayer(String prayerName, {bool onTime = true}) async {
    if (_userId == null) return;
    await SupabaseService.client.rpc(
      'complete_prayer',
      params: {
        'p_prayer_name': prayerName,
        'p_on_time': onTime,
      },
    );
  }

  Future<void> setFocusSession(bool enabled) async {
    if (_userId == null) return;
    await SupabaseService.client.rpc(
      'set_focus_session',
      params: {'p_enabled': enabled},
    );
  }

  Stream<List<UserPrayerLogModel>> watchPrayerLogs() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_prayer_logs')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) => rows
            .where((r) => r['prayer_date'] == _todayIso)
            .map(UserPrayerLogModel.fromJson)
            .toList());
  }

  Stream<List<UserLockedAppModel>> watchLockedApps() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_locked_apps')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) => rows
            .where((r) => r['is_active'] == true)
            .map(UserLockedAppModel.fromJson)
            .toList());
  }

  Stream<Map<String, dynamic>?> watchUserRow() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((rows) => rows.isEmpty ? null : rows.first);
  }

  Stream<List<Map<String, dynamic>>> watchWeeklyActivity() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_weekly_activity')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId);
  }

  Stream<List<Map<String, dynamic>>> watchDailySummary() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_daily_summary')
        .stream(primaryKey: ['user_id', 'summary_date'])
        .eq('user_id', userId);
  }
}

class _UserStats {
  const _UserStats({required this.streakCount, required this.focusEnabled});

  final int streakCount;
  final bool focusEnabled;
}
