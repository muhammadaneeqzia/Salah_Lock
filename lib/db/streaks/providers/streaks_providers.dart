import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/streaks/repositories/streaks_repository.dart';

class StreaksState {
  const StreaksState({
    this.streakCount = 0,
    this.weeklyScores = const [0, 0, 0, 0, 0, 0, 0],
    this.monthDays = const [],
    this.completedToday = 0,
    this.totalToday = 5,
    this.isLoading = true,
  });

  final int streakCount;
  final List<double> weeklyScores;
  final List<StreakDayModel> monthDays;
  final int completedToday;
  final int totalToday;
  final bool isLoading;

  double get weekProgress {
    if (weeklyScores.isEmpty) return 0;
    return weeklyScores.reduce((a, b) => a + b) / weeklyScores.length;
  }

  StreaksState copyWith({
    int? streakCount,
    List<double>? weeklyScores,
    List<StreakDayModel>? monthDays,
    int? completedToday,
    int? totalToday,
    bool? isLoading,
  }) {
    return StreaksState(
      streakCount: streakCount ?? this.streakCount,
      weeklyScores: weeklyScores ?? this.weeklyScores,
      monthDays: monthDays ?? this.monthDays,
      completedToday: completedToday ?? this.completedToday,
      totalToday: totalToday ?? this.totalToday,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final streaksRepositoryProvider = Provider<StreaksRepository>((ref) {
  return const StreaksRepository();
});

final streaksProvider =
    StateNotifierProvider<StreaksNotifier, StreaksState>((ref) {
  return StreaksNotifier(ref);
});

class StreaksNotifier extends StateNotifier<StreaksState> {
  StreaksNotifier(this._ref) : super(const StreaksState()) {
    _init();
  }

  final Ref _ref;
  final List<StreamSubscription<dynamic>> _subs = [];

  Future<void> _init() async {
    if (!SupabaseService.hasSession) {
      state = const StreaksState(isLoading: false);
      return;
    }

    await reload();
    _listenRealtime();
  }

  void _listenRealtime() {
    final repo = _ref.read(homeRepositoryProvider);
    _subs.add(repo.watchPrayerLogs().listen((_) => reload()));
    _subs.add(repo.watchWeeklyActivity().listen((_) => reload()));
    _subs.add(repo.watchUserRow().listen((_) => reload()));
  }

  Future<void> reload() async {
    try {
      final repo = _ref.read(streaksRepositoryProvider);
      final profile = _ref.read(userProfileProvider);
      final dashboard = _ref.read(homeDashboardProvider);

      final month = await repo.fetchMonthDays();
      final streak = dashboard.streakCount > 0
          ? dashboard.streakCount
          : profile.streakCount;

      state = StreaksState(
        isLoading: false,
        streakCount: streak,
        weeklyScores: dashboard.weeklyScores,
        monthDays: month,
        completedToday: dashboard.completedPrayers,
        totalToday: dashboard.totalPrayers,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
