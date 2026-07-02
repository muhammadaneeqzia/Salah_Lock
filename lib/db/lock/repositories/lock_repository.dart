import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/lock/models/user_locked_app_entry.dart';

class LockSessionModel {
  const LockSessionModel({
    required this.id,
    required this.prayerName,
    required this.status,
    required this.startedAt,
    this.endedAt,
    this.lockedMinutes = 0,
  });

  final String id;
  final String prayerName;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int lockedMinutes;

  bool get isActive => status == 'active';

  factory LockSessionModel.fromJson(Map<String, dynamic> json) {
    return LockSessionModel(
      id: json['id'] as String,
      prayerName: json['prayer_name'] as String,
      status: json['status'] as String? ?? 'active',
      startedAt: DateTime.parse(json['started_at'] as String),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      lockedMinutes: (json['locked_minutes'] as num?)?.toInt() ?? 0,
    );
  }
}

class VerificationRecordModel {
  const VerificationRecordModel({
    required this.id,
    required this.prayerName,
    required this.approved,
    required this.confidence,
    required this.summary,
    required this.createdAt,
  });

  final String id;
  final String prayerName;
  final bool approved;
  final double confidence;
  final String summary;
  final DateTime createdAt;

  factory VerificationRecordModel.fromJson(Map<String, dynamic> json) {
    return VerificationRecordModel(
      id: json['id'] as String,
      prayerName: json['prayer_name'] as String,
      approved: json['approved'] as bool? ?? false,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      summary: json['ai_summary'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class LockRepository {
  const LockRepository();

  String? get _userId => SupabaseService.currentUser?.id;

  String get _todayIso {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  Future<List<UserLockedAppEntry>> fetchBlockedApps() async {
    final userId = _userId;
    if (userId == null) return [];

    final rows = await SupabaseService.client
        .from('user_locked_apps')
        .select()
        .eq('user_id', userId)
        .eq('is_active', true)
        .order('app_name');

    return (rows as List)
        .map((e) => UserLockedAppEntry.fromJson(e as Map<String, dynamic>))
        .where((e) => e.packageName.trim().isNotEmpty)
        .toList();
  }

  Future<void> endActiveLock() async {
    if (_userId == null) return;
    try {
      await SupabaseService.client.rpc('end_active_lock_sessions');
    } catch (_) {
      await SupabaseService.client
          .from('user_lock_sessions')
          .update({'status': 'expired', 'ended_at': DateTime.now().toIso8601String()})
          .eq('user_id', _userId!)
          .eq('status', 'active');
    }
  }

  Future<void> addBlockedApp({
    required String appName,
    required String packageName,
  }) async {
    final userId = _userId;
    if (userId == null) return;

    final existing = await SupabaseService.client
        .from('user_locked_apps')
        .select('id')
        .eq('user_id', userId)
        .eq('package_name', packageName)
        .maybeSingle();

    if (existing != null) {
      await SupabaseService.client
          .from('user_locked_apps')
          .update({'is_active': true, 'app_name': appName})
          .eq('id', existing['id'] as String);
    } else {
      await SupabaseService.client.from('user_locked_apps').insert({
        'user_id': userId,
        'app_name': appName,
        'package_name': packageName,
        'is_active': true,
      });
    }
  }

  Future<void> removeBlockedApp(String id) async {
    await SupabaseService.client
        .from('user_locked_apps')
        .update({'is_active': false})
        .eq('id', id);
  }

  Future<LockSessionModel?> fetchActiveSession() async {
    final userId = _userId;
    if (userId == null) return null;

    final row = await SupabaseService.client
        .from('user_lock_sessions')
        .select()
        .eq('user_id', userId)
        .eq('prayer_date', _todayIso)
        .eq('status', 'active')
        .maybeSingle();

    if (row == null) return null;
    return LockSessionModel.fromJson(row);
  }

  Future<String> startLockSession(String prayerName) async {
    final result = await SupabaseService.client.rpc(
      'start_prayer_lock_session',
      params: {'p_prayer_name': prayerName},
    );
    return result.toString();
  }

  Future<void> unlockAfterVerification({
    required String prayerName,
    required bool approved,
    required double confidence,
    required String summary,
  }) async {
    await SupabaseService.client.rpc(
      'unlock_after_prayer_verification',
      params: {
        'p_prayer_name': prayerName,
        'p_approved': approved,
        'p_confidence': confidence,
        'p_summary': summary,
      },
    );
  }

  Future<List<VerificationRecordModel>> fetchRecentVerifications({int limit = 10}) async {
    final userId = _userId;
    if (userId == null) return [];

    final rows = await SupabaseService.client
        .from('prayer_verifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List)
        .map((e) => VerificationRecordModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> fetchTodayLockedMinutes() async {
    final userId = _userId;
    if (userId == null) return 0;

    final row = await SupabaseService.client
        .from('user_daily_summary')
        .select('locked_minutes')
        .eq('user_id', userId)
        .eq('summary_date', _todayIso)
        .maybeSingle();

    return (row?['locked_minutes'] as num?)?.toInt() ?? 0;
  }

  Stream<List<UserLockedAppEntry>> watchBlockedApps() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_locked_apps')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) => rows
            .where((r) => r['is_active'] == true)
            .map(UserLockedAppEntry.fromJson)
            .toList());
  }

  Stream<LockSessionModel?> watchActiveSession() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_lock_sessions')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) {
      final active = rows.where(
        (r) =>
            r['prayer_date'] == _todayIso && r['status'] == 'active',
      );
      if (active.isEmpty) return null;
      return LockSessionModel.fromJson(active.first);
    });
  }
}
