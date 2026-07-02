import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/utils/hijri_parse.dart';
import 'package:nimazapp/db/ramadan/repositories/ramadan_repository.dart';

final ramadanRepositoryProvider = Provider<RamadanRepository>((ref) {
  return const RamadanRepository();
});

final isRamadanProvider = Provider<bool>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  return HijriParse.monthNumber(timings?.date.hijri) == 9;
});

final ramadanStatsProvider = FutureProvider.autoDispose<RamadanStats>((ref) async {
  return ref.read(ramadanRepositoryProvider).fetchStats(days: 30);
});

final todayFastingProvider = FutureProvider.autoDispose<bool>((ref) async {
  return ref.read(ramadanRepositoryProvider).isFastedToday();
});

final ramadanHubProvider =
    StateNotifierProvider<RamadanHubNotifier, RamadanHubState>((ref) {
  return RamadanHubNotifier(ref);
});

class RamadanHubState {
  const RamadanHubState({
    this.fastedToday = false,
    this.stats,
    this.isLoading = true,
  });

  final bool fastedToday;
  final RamadanStats? stats;
  final bool isLoading;

  RamadanHubState copyWith({
    bool? fastedToday,
    RamadanStats? stats,
    bool? isLoading,
  }) {
    return RamadanHubState(
      fastedToday: fastedToday ?? this.fastedToday,
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class RamadanHubNotifier extends StateNotifier<RamadanHubState> {
  RamadanHubNotifier(this._ref) : super(const RamadanHubState()) {
    _init();
  }

  final Ref _ref;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  Future<void> _init() async {
    await reload();
    _sub = _ref.read(ramadanRepositoryProvider).watchFasting().listen((_) {
      reload();
    });
  }

  Future<void> reload() async {
    state = state.copyWith(isLoading: true);
    final repo = _ref.read(ramadanRepositoryProvider);
    final fasted = await repo.isFastedToday();
    final stats = await repo.fetchStats();
    state = RamadanHubState(fastedToday: fasted, stats: stats, isLoading: false);
  }

  Future<bool> toggleToday() async {
    final on = await _ref.read(ramadanRepositoryProvider).toggleToday();
    await reload();
    return on;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
