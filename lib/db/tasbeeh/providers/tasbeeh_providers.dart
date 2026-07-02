import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/tasbeeh/models/tasbeeh_model.dart';
import 'package:nimazapp/db/tasbeeh/repositories/tasbeeh_repository.dart';

final tasbeehRepositoryProvider = Provider<TasbeehRepository>((ref) {
  return const TasbeehRepository();
});

/// Selected tasbeeh chip — triggers UI rebuild when changed.
final tasbeehSelectedIdProvider = StateProvider<String?>((ref) => null);

final tasbeehListProvider =
    StateNotifierProvider<TasbeehListNotifier, AsyncValue<List<TasbeehModel>>>(
  (ref) => TasbeehListNotifier(ref),
);

class TasbeehListNotifier extends StateNotifier<AsyncValue<List<TasbeehModel>>> {
  TasbeehListNotifier(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  final Ref _ref;
  StreamSubscription<List<TasbeehModel>>? _sub;

  String? get selectedId => _ref.read(tasbeehSelectedIdProvider);

  TasbeehModel? get selected {
    final list = state.valueOrNull;
    if (list == null || list.isEmpty) return null;
    final id = selectedId;
    if (id != null) {
      for (final t in list) {
        if (t.id == id) return t;
      }
    }
    return list.first;
  }

  void _setSelectedId(String? id) {
    _ref.read(tasbeehSelectedIdProvider.notifier).state = id;
  }

  List<TasbeehModel> _updateItem(
    List<TasbeehModel> list,
    String id,
    TasbeehModel Function(TasbeehModel) transform,
  ) {
    return list
        .map((item) => item.id == id ? transform(item) : item)
        .toList();
  }

  Future<void> _init() async {
    if (!SupabaseService.hasSession) {
      state = const AsyncValue.data([]);
      _setSelectedId(null);
      return;
    }

    try {
      final repo = _ref.read(tasbeehRepositoryProvider);
      await repo.ensureDefaults();
      final list = await repo.fetchAll();
      _setSelectedId(
        _ref.read(tasbeehSelectedIdProvider) ??
            (list.isNotEmpty ? list.first.id : null),
      );
      state = AsyncValue.data(list);

      _sub?.cancel();
      _sub = repo.watchAll().listen(
        (list) {
          final currentId = _ref.read(tasbeehSelectedIdProvider);
          if (currentId == null && list.isNotEmpty) {
            _setSelectedId(list.first.id);
          }
          state = AsyncValue.data(list);
        },
        onError: (e, st) => state = AsyncValue.error(e, st),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void select(String id) {
    _setSelectedId(id);
    final list = state.valueOrNull;
    if (list != null) state = AsyncValue.data([...list]);
  }

  Future<void> refresh() => _init();

  Future<void> incrementSelected() async {
    final t = selected;
    if (t == null) return;

    final list = state.valueOrNull;
    if (list != null) {
      state = AsyncValue.data(
        _updateItem(
          list,
          t.id,
          (item) => item.copyWith(
            count: item.count + 1,
            totalLifetime: item.totalLifetime + 1,
          ),
        ),
      );
    }

    try {
      final newCount =
          await _ref.read(tasbeehRepositoryProvider).increment(t.id);
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data(
          _updateItem(
            current,
            t.id,
            (item) => item.copyWith(
              count: newCount,
              totalLifetime: item.totalLifetime < newCount
                  ? newCount
                  : item.totalLifetime,
            ),
          ),
        );
      }
    } catch (e, st) {
      await refresh();
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> resetSelected() async {
    final t = selected;
    if (t == null) return;

    final list = state.valueOrNull;
    if (list != null) {
      state = AsyncValue.data(
        _updateItem(list, t.id, (item) => item.copyWith(count: 0)),
      );
    }

    try {
      await _ref.read(tasbeehRepositoryProvider).reset(t.id);
    } catch (e, st) {
      await refresh();
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<TasbeehModel> create({
    required String title,
    String arabicLabel = '',
    int? targetCount,
  }) async {
    final created = await _ref.read(tasbeehRepositoryProvider).create(
          title: title,
          arabicLabel: arabicLabel,
          targetCount: targetCount,
        );
    _setSelectedId(created.id);
    await refresh();
    return created;
  }

  Future<void> deleteSelected() async {
    final t = selected;
    if (t == null) return;
    await _ref.read(tasbeehRepositoryProvider).delete(t.id);
    _setSelectedId(null);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Active tasbeeh — always derived from live list + selected id.
final activeTasbeehProvider = Provider<TasbeehModel?>((ref) {
  final list = ref.watch(tasbeehListProvider).valueOrNull;
  if (list == null || list.isEmpty) return null;

  final id = ref.watch(tasbeehSelectedIdProvider) ?? list.first.id;
  for (final t in list) {
    if (t.id == id) return t;
  }
  return list.first;
});

final tasbeehTotalCountProvider = Provider<int>((ref) {
  return ref.watch(tasbeehListProvider).valueOrNull?.fold<int>(
        0,
        (sum, t) => sum + t.count,
      ) ??
      0;
});
