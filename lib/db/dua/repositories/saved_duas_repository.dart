import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/dua/models/saved_dua_model.dart';

class SavedDuasRepository {
  const SavedDuasRepository();

  Future<List<SavedDuaModel>> fetchAll() async {
    if (!SupabaseService.hasSession) return [];
    final rows = await SupabaseService.client
        .from('user_saved_duas')
        .select()
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => SavedDuaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save({
    required String title,
    required String arabic,
    required String transliteration,
    required String translation,
    String category = 'general',
  }) async {
    if (!SupabaseService.hasSession) return;
    await SupabaseService.client.from('user_saved_duas').insert({
      'user_id': SupabaseService.currentUser!.id,
      'title': title,
      'arabic': arabic,
      'transliteration': transliteration,
      'translation': translation,
      'category': category,
    });
  }

  Future<void> remove(String id) async {
    if (!SupabaseService.hasSession) return;
    await SupabaseService.client.from('user_saved_duas').delete().eq('id', id);
  }

  Stream<List<Map<String, dynamic>>> watchAll() {
    if (!SupabaseService.hasSession) return const Stream.empty();
    return SupabaseService.client
        .from('user_saved_duas')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }
}
