import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/tasbeeh/models/tasbeeh_model.dart';

class TasbeehRepository {
  const TasbeehRepository();

  String? get _userId => SupabaseService.currentUser?.id;

  Future<void> ensureDefaults() async {
    if (_userId == null) return;
    await SupabaseService.client.rpc('ensure_my_tasbeeh');
  }

  Future<List<TasbeehModel>> fetchAll() async {
    final userId = _userId;
    if (userId == null) return [];

    await ensureDefaults();

    final rows = await SupabaseService.client
        .from('user_tasbeeh')
        .select()
        .eq('user_id', userId)
        .order('is_pinned', ascending: false)
        .order('updated_at', ascending: false);

    return (rows as List)
        .map((e) => TasbeehModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Stream<List<TasbeehModel>> watchAll() {
    final userId = _userId;
    if (userId == null) return const Stream.empty();

    return SupabaseService.client
        .from('user_tasbeeh')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) {
          final list = rows.map(TasbeehModel.fromJson).toList()
            ..sort((a, b) {
              if (a.isPinned != b.isPinned) {
                return a.isPinned ? -1 : 1;
              }
              return b.updatedAt.compareTo(a.updatedAt);
            });
          return list;
        });
  }

  Future<TasbeehModel> create({
    required String title,
    String arabicLabel = '',
    int? targetCount,
  }) async {
    final userId = _userId;
    if (userId == null) throw StateError('Not signed in');

    final row = await SupabaseService.client
        .from('user_tasbeeh')
        .insert({
          'user_id': userId,
          'title': title.trim(),
          'arabic_label': arabicLabel.trim(),
          'target_count': targetCount,
          'is_pinned': false,
        })
        .select()
        .single();

    return TasbeehModel.fromJson(row);
  }

  Future<int> increment(String id) async {
    final result = await SupabaseService.client.rpc(
      'increment_tasbeeh',
      params: {'p_tasbeeh_id': id},
    );
    return (result as num?)?.toInt() ?? 0;
  }

  Future<void> reset(String id) async {
    await SupabaseService.client.rpc(
      'reset_tasbeeh',
      params: {'p_tasbeeh_id': id},
    );
  }

  Future<void> delete(String id) async {
    await SupabaseService.client.from('user_tasbeeh').delete().eq('id', id);
  }

  Future<void> updateMeta({
    required String id,
    String? title,
    String? arabicLabel,
    int? targetCount,
    bool clearTarget = false,
  }) async {
    final payload = <String, dynamic>{};
    if (title != null) payload['title'] = title.trim();
    if (arabicLabel != null) payload['arabic_label'] = arabicLabel.trim();
    if (clearTarget) {
      payload['target_count'] = null;
    } else if (targetCount != null) {
      payload['target_count'] = targetCount;
    }

    if (payload.isEmpty) return;

    await SupabaseService.client
        .from('user_tasbeeh')
        .update(payload)
        .eq('id', id);
  }
}
