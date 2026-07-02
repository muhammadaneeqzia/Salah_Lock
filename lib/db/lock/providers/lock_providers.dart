import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/home/providers/home_providers.dart';
import 'package:nimazapp/db/lock/repositories/lock_repository.dart';
import 'package:nimazapp/db/lock/services/app_lock_platform.dart';
import 'package:nimazapp/db/lock/services/gemini_verification_service.dart';
import 'package:nimazapp/db/lock/services/prayer_verification_exception.dart';
import 'package:nimazapp/db/lock/services/lock_permissions_service.dart';
import 'package:nimazapp/db/lock/models/user_locked_app_entry.dart';
import 'package:nimazapp/core/navigation/app_navigation.dart';
import 'package:nimazapp/db/lock/utils/prayer_lock_window.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/streaks/providers/streaks_providers.dart';

final lockRepositoryProvider = Provider<LockRepository>((ref) {
  return const LockRepository();
});

final geminiVerificationServiceProvider = Provider<GeminiVerificationService>((ref) {
  return const GeminiVerificationService();
});

final lockPermissionsServiceProvider = Provider<LockPermissionsService>((ref) {
  return const LockPermissionsService();
});

final prayerLockWindowProvider = Provider<PrayerLockWindow>((ref) {
  return PrayerLockWindow.evaluate(
    timings: ref.watch(prayerTimingsProvider),
    slot: ref.watch(prayerSlotProvider),
    dashboard: ref.watch(homeDashboardProvider),
  );
});

final shouldShowLockOverlayProvider = Provider<bool>((ref) {
  final lock = ref.watch(appLockProvider);
  final window = ref.watch(prayerLockWindowProvider);
  final hasPackages = lock.blockedApps.any((a) => a.packageName.isNotEmpty);
  return lock.isLockEngaged &&
      window.isInWindow &&
      hasPackages &&
      lock.activePrayerName != null;
});

class AppLockState {
  const AppLockState({
    this.blockedApps = const [],
    this.activeSession,
    this.verifications = const [],
    this.lockedMinutesToday = 0,
    this.isLockEngaged = false,
    this.activePrayerName,
    this.waitingForPrayerTime = false,
    this.isLoading = true,
    this.isVerifying = false,
    this.error,
    this.lastVerificationMessage,
    this.nativeLockSupported = false,
  });

  final List<UserLockedAppEntry> blockedApps;
  final LockSessionModel? activeSession;
  final List<VerificationRecordModel> verifications;
  final int lockedMinutesToday;
  final bool isLockEngaged;
  final String? activePrayerName;
  final bool waitingForPrayerTime;
  final bool isLoading;
  final bool isVerifying;
  final Object? error;
  final String? lastVerificationMessage;
  final bool nativeLockSupported;

  AppLockState copyWith({
    List<UserLockedAppEntry>? blockedApps,
    LockSessionModel? activeSession,
    List<VerificationRecordModel>? verifications,
    int? lockedMinutesToday,
    bool? isLockEngaged,
    String? activePrayerName,
    bool? waitingForPrayerTime,
    bool? isLoading,
    bool? isVerifying,
    Object? error,
    String? lastVerificationMessage,
    bool? nativeLockSupported,
    bool clearSession = false,
    bool clearError = false,
  }) {
    return AppLockState(
      blockedApps: blockedApps ?? this.blockedApps,
      activeSession: clearSession ? null : (activeSession ?? this.activeSession),
      verifications: verifications ?? this.verifications,
      lockedMinutesToday: lockedMinutesToday ?? this.lockedMinutesToday,
      isLockEngaged: isLockEngaged ?? this.isLockEngaged,
      activePrayerName: activePrayerName ?? this.activePrayerName,
      waitingForPrayerTime: waitingForPrayerTime ?? this.waitingForPrayerTime,
      isLoading: isLoading ?? this.isLoading,
      isVerifying: isVerifying ?? this.isVerifying,
      error: clearError ? null : (error ?? this.error),
      lastVerificationMessage:
          lastVerificationMessage ?? this.lastVerificationMessage,
      nativeLockSupported: nativeLockSupported ?? this.nativeLockSupported,
    );
  }
}

final appLockProvider =
    StateNotifierProvider<AppLockNotifier, AppLockState>((ref) {
  return AppLockNotifier(ref);
});

class AppLockNotifier extends StateNotifier<AppLockState> {
  AppLockNotifier(this._ref) : super(const AppLockState()) {
    _init();
  }

  final Ref _ref;
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _prayerTick;
  String? _sessionPrayerKey;

  Future<void> _init() async {
    if (!SupabaseService.hasSession) {
      state = state.copyWith(isLoading: false);
      return;
    }

    _ref.listen(prayerTimingsProvider, (_, _) => _syncPrayerLock());
    _ref.listen(prayerSlotProvider, (_, _) => _syncPrayerLock());
    _ref.listen(homeDashboardProvider, (_, _) => _syncPrayerLock());

    final supported = await AppLockPlatform.instance.isSupported();
    state = state.copyWith(nativeLockSupported: supported);

    await reload();
    _listenRealtime();
    _prayerTick = Timer.periodic(const Duration(seconds: 15), (_) {
      _syncPrayerLock();
    });
    await _syncPrayerLock();
  }

  void _listenRealtime() {
    final repo = _ref.read(lockRepositoryProvider);
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _subs.add(repo.watchBlockedApps().listen((_) => reload()));
    _subs.add(repo.watchActiveSession().listen((_) {
      reload().then((_) => _syncPrayerLock());
    }));
  }

  Future<void> reload() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(lockRepositoryProvider);
      final apps = await repo.fetchBlockedApps();
      final session = await repo.fetchActiveSession();
      final verifications = await repo.fetchRecentVerifications();
      final minutes = await repo.fetchTodayLockedMinutes();

      state = state.copyWith(
        isLoading: false,
        blockedApps: apps,
        activeSession: session,
        verifications: verifications,
        lockedMinutesToday: minutes,
        isLockEngaged: session?.isActive ?? false,
        activePrayerName: session?.prayerName,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<void> _syncPrayerLock() async {
    if (!SupabaseService.hasSession) return;

    final window = _ref.read(prayerLockWindowProvider);
    final validApps = state.blockedApps
        .where((a) => a.packageName.trim().isNotEmpty)
        .toList();

    if (validApps.isEmpty) {
      await _releaseLock();
      state = state.copyWith(
        waitingForPrayerTime: true,
        isLockEngaged: false,
        clearSession: true,
      );
      return;
    }

    if (!window.isInWindow || window.currentPrayer == null) {
      await _releaseLock();
      state = state.copyWith(
        waitingForPrayerTime: true,
        isLockEngaged: false,
        clearSession: true,
      );
      return;
    }

    final prayer = window.currentPrayer!.apiKey;
    final sessionKey = '${prayer}_${DateTime.now().toIso8601String().substring(0, 10)}';

    if (_sessionPrayerKey != sessionKey || !state.isLockEngaged) {
      await _ref.read(lockRepositoryProvider).startLockSession(prayer);
      _sessionPrayerKey = sessionKey;
      await reload();
    }

    state = state.copyWith(
      waitingForPrayerTime: false,
      isLockEngaged: true,
      activePrayerName: prayer,
    );

    await _applyNativeLock(prayer, validApps);
  }

  Future<void> _releaseLock() async {
    _sessionPrayerKey = null;
    await _ref.read(lockRepositoryProvider).endActiveLock();
    await _endNativeLock();
  }

  Future<void> _applyNativeLock(
    String prayer,
    List<UserLockedAppEntry> apps,
  ) async {
    final packages = apps.map((a) => a.packageName).toList();
    final prayerLabel = _formatPrayerName(prayer);
    await AppLockPlatform.instance.setLockActive(
      active: packages.isNotEmpty,
      blockedPackages: packages,
      title: '$prayerLabel prayer time',
      message:
          'It is $prayerLabel time. Open SalahLock and verify your salah to use locked apps again.',
    );
  }

  String _formatPrayerName(String prayer) {
    if (prayer.isEmpty) return 'Prayer';
    return '${prayer[0].toUpperCase()}${prayer.substring(1)}';
  }

  Future<void> _endNativeLock() async {
    await AppLockPlatform.instance.setLockActive(
      active: false,
      blockedPackages: const [],
      message: '',
    );
  }

  Future<void> addApp(String name, String packageName) async {
    if (packageName.trim().isEmpty) return;
    await _ref.read(lockRepositoryProvider).addBlockedApp(
          appName: name,
          packageName: packageName,
        );
    await reload();
    await _ref.read(homeDashboardProvider.notifier).refresh();
    await _syncPrayerLock();
  }

  Future<void> removeApp(String id) async {
    await _ref.read(lockRepositoryProvider).removeBlockedApp(id);
    await reload();
    await _ref.read(homeDashboardProvider.notifier).refresh();
    await _syncPrayerLock();
  }

  Future<PrayerVerificationResult> verifyWithImage({
    required List<int> bytes,
    required String mimeType,
  }) async {
    final window = _ref.read(prayerLockWindowProvider);
    final prayer = state.activePrayerName ??
        window.currentPrayer?.apiKey ??
        _ref.read(prayerSlotProvider)?.currentPrayer.apiKey;

    if (prayer == null || prayer.isEmpty) {
      throw StateError(
        'No prayer window is active. Wait for adhan time or open Lock from Home.',
      );
    }

    state = state.copyWith(isVerifying: true, clearError: true);

    try {
      final ai = await _ref.read(geminiVerificationServiceProvider).verifyPrayerPhoto(
            imageBytes: bytes,
            mimeType: mimeType,
            prayerName: prayer,
          );

      try {
        await _ref.read(lockRepositoryProvider).unlockAfterVerification(
              prayerName: prayer,
              approved: ai.approved,
              confidence: ai.confidence,
              summary: ai.reason,
            );
      } catch (e) {
        throw PrayerVerificationException(friendlyVerificationError(e));
      }

      if (ai.approved) {
        _sessionPrayerKey = null;
        await _endNativeLock();
        await _ref.read(homeDashboardProvider.notifier).refresh();
        await _ref.read(prayerControllerProvider.notifier).refresh();
        await _ref.read(streaksProvider.notifier).reload();
        state = state.copyWith(
          isVerifying: false,
          isLockEngaged: false,
          waitingForPrayerTime: true,
          clearSession: true,
          lastVerificationMessage: ai.usedFallback
              ? ai.reason
              : 'Approved — apps unlocked. ${ai.reason}',
        );
      } else {
        state = state.copyWith(
          isVerifying: false,
          lastVerificationMessage: 'Could not confirm yet. ${ai.reason}',
        );
      }

      await reload();
      await _syncPrayerLock();

      if (ai.approved) {
        navigateToHomeAfterUnlock();
      }

      return ai;
    } on PrayerVerificationException catch (e) {
      state = state.copyWith(isVerifying: false, error: e.message);
      rethrow;
    } catch (e) {
      final msg = friendlyVerificationError(e);
      state = state.copyWith(isVerifying: false, error: msg);
      throw PrayerVerificationException(msg);
    }
  }

  Future<void> requestPermissions() async {
    await _ref.read(lockPermissionsServiceProvider).requestAll();
  }

  @override
  void dispose() {
    _prayerTick?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

final installedAppsProvider = FutureProvider.autoDispose<List<DeviceAppInfo>>((ref) async {
  return AppLockPlatform.instance.getInstalledApps();
});

final lockPermissionsProvider = FutureProvider<Map<String, bool>>((ref) async {
  return ref.read(lockPermissionsServiceProvider).checkLockPermissions();
});
