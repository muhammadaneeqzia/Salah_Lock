import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/dua/models/saved_dua_model.dart';
import 'package:nimazapp/db/dua/repositories/saved_duas_repository.dart';

final savedDuasRepositoryProvider = Provider<SavedDuasRepository>((ref) {
  return const SavedDuasRepository();
});

final savedDuasProvider =
    StateNotifierProvider<SavedDuasNotifier, AsyncValue<List<SavedDuaModel>>>((ref) {
  return SavedDuasNotifier(ref);
});

class SavedDuasNotifier extends StateNotifier<AsyncValue<List<SavedDuaModel>>> {
  SavedDuasNotifier(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  final Ref _ref;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  Future<void> _init() async {
    await reload();
    final repo = _ref.read(savedDuasRepositoryProvider);
    _sub = repo.watchAll().listen((_) => reload());
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _ref.read(savedDuasRepositoryProvider).fetchAll(),
    );
  }

  Future<void> saveDua({
    required String title,
    required String arabic,
    required String transliteration,
    required String translation,
    String category = 'general',
  }) async {
    await _ref.read(savedDuasRepositoryProvider).save(
          title: title,
          arabic: arabic,
          transliteration: transliteration,
          translation: translation,
          category: category,
        );
    await reload();
  }

  Future<void> remove(String id) async {
    await _ref.read(savedDuasRepositoryProvider).remove(id);
    await reload();
  }

  bool isTitleSaved(String title, List<SavedDuaModel> list) {
    return list.any((d) => d.title == title);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
