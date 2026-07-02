import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/home/models/home_dashboard_model.dart';
import 'package:nimazapp/db/home/repositories/home_repository.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/utils/prayer_time_parser.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return const HomeRepository();
});

final homeDashboardProvider =
    StateNotifierProvider<HomeDashboardNotifier, HomeDashboardModel>((ref) {
  return HomeDashboardNotifier(ref);
});

class HomeDashboardNotifier extends StateNotifier<HomeDashboardModel> {
  HomeDashboardNotifier(this._ref) : super(const HomeDashboardModel()) {
    _start();
  }

  final Ref _ref;
  final List<StreamSubscription<dynamic>> _subs = [];

  Future<void> _start() async {
    if (!SupabaseService.hasSession) {
      state = const HomeDashboardModel(isLoading: false);
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    _ref.read(prayerControllerProvider.notifier).refresh();

    try {
      final repo = _ref.read(homeRepositoryProvider);
      state = await repo.fetchDashboard();
      _listenRealtime(repo);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  void _listenRealtime(HomeRepository repo) {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();

    Future<void> reload() async {
      try {
        state = await repo.fetchDashboard();
      } catch (e) {
        state = state.copyWith(error: e);
      }
    }

    _subs.add(repo.watchPrayerLogs().listen((_) => reload()));
    _subs.add(repo.watchLockedApps().listen((_) => reload()));
    _subs.add(repo.watchUserRow().listen((_) => reload()));
    _subs.add(repo.watchWeeklyActivity().listen((_) => reload()));
    _subs.add(repo.watchDailySummary().listen((_) => reload()));
  }

  Future<void> refresh() => _start();

  Future<void> syncActivePrayerFromApi() async {
    final current = _ref.read(currentPrayerProvider);
    if (current == null) return;
    await _ref.read(homeRepositoryProvider).syncActivePrayer(current.apiKey);
    await refresh();
  }

  Future<void> completeCurrentPrayer({bool onTime = true}) async {
    final current = _ref.read(currentPrayerProvider);
    if (current == null) return;
    await completePrayerByName(current.apiKey, onTime: onTime);
  }

  Future<void> completePrayerByName(String prayerKey, {bool onTime = true}) async {
    await _ref
        .read(homeRepositoryProvider)
        .completePrayer(prayerKey, onTime: onTime);
    await refresh();
    await _ref.read(prayerControllerProvider.notifier).refresh();
  }

  Future<void> setFocusSession(bool enabled) async {
    await _ref.read(homeRepositoryProvider).setFocusSession(enabled);
    state = state.copyWith(focusSessionEnabled: enabled);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

/// Formatted prayer time for home card (e.g. 12:45 PM).
final homeCurrentPrayerTimeProvider = Provider<String?>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  final current = ref.watch(currentPrayerProvider);
  if (timings == null || current == null) return null;

  final raw = timings.timeFor(current);
  if (raw == null) return null;

  final dt = PrayerTimeParser.parseOnDate(raw, DateTime.now());
  return DateFormat.jm().format(dt);
});

final homeCountdownLabelProvider = Provider<String>((ref) {
  final countdown = ref.watch(prayerCountdownProvider);
  return countdown.when(
    data: (c) => 'in ${c.formatted}',
    loading: () => '…',
    error: (_, _) => '—',
  );
});

final homeNextPrayerLabelProvider = Provider<String>((ref) {
  final next = ref.watch(nextPrayerProvider);
  if (next == null) return 'Next prayer';
  return 'Next: ${next.apiKey}';
});

final homeNextPrayerTimeProvider = Provider<String?>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  final next = ref.watch(nextPrayerProvider);
  if (timings == null || next == null) return null;
  final raw = timings.timeFor(next);
  if (raw == null) return null;
  final dt = PrayerTimeParser.parseOnDate(raw, DateTime.now());
  return DateFormat.jm().format(dt);
});

final homeNextPrayerSummaryProvider = Provider<String>((ref) {
  final next = ref.watch(nextPrayerProvider);
  final time = ref.watch(homeNextPrayerTimeProvider);
  final countdown = ref.watch(homeCountdownLabelProvider);
  if (next == null) return 'Loading prayer times…';
  final at = time != null ? ' at $time' : '';
  return '${next.apiKey}$at · $countdown';
});

final homeFocusSubtitleProvider = Provider<String>((ref) {
  final countdown = ref.watch(prayerCountdownProvider);
  final next = ref.watch(nextPrayerProvider);
  final nextName = next?.apiKey ?? 'prayer';
  return countdown.when(
    data: (c) => 'Deep work until $nextName · ${c.formatted} left',
    loading: () => 'Deep work session',
    error: (_, _) => 'Deep work session',
  );
});
