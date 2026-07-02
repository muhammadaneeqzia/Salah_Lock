import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/prayer/api/prayer_api_service.dart';
import 'package:nimazapp/db/prayer/api/prayer_dio_client.dart';
import 'package:nimazapp/db/prayer/cache/prayer_cache_service.dart';
import 'package:nimazapp/db/prayer/core/prayer_hive_service.dart';
import 'package:nimazapp/db/prayer/constants/prayer_api_constants.dart';
import 'package:nimazapp/db/prayer/location/prayer_location_service.dart';
import 'package:nimazapp/db/prayer/models/prayer_calendar_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';
import 'package:nimazapp/db/prayer/models/prayer_slot_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';
import 'package:nimazapp/db/prayer/providers/prayer_countdown_state.dart';
import 'package:nimazapp/db/prayer/providers/prayer_state.dart';
import 'package:nimazapp/db/prayer/repository/prayer_repository.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/prayer/utils/prayer_countdown_formatter.dart';
import 'package:nimazapp/db/prayer/utils/prayer_detector.dart';
import 'package:nimazapp/db/prayer/utils/prayer_location_resolver.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final prayerDioClientProvider = Provider<PrayerDioClient>((ref) {
  return PrayerDioClient();
});

final prayerApiServiceProvider = Provider<PrayerApiService>((ref) {
  return PrayerApiService(ref.watch(prayerDioClientProvider));
});

final prayerCacheServiceProvider = Provider<PrayerCacheService>((ref) {
  return PrayerHiveService.cache;
});

final prayerLocationServiceProvider = Provider<PrayerLocationService>((ref) {
  return PrayerLocationService();
});

final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  return PrayerRepository(
    api: ref.watch(prayerApiServiceProvider),
    cache: ref.watch(prayerCacheServiceProvider),
    location: ref.watch(prayerLocationServiceProvider),
  );
});

final prayerCalculationMethodProvider = StateProvider<int>(
  (ref) => PrayerApiConstants.defaultCalculationMethod,
);

final prayerLocationProvider =
    StateNotifierProvider<PrayerLocationNotifier, AsyncValue<PrayerLocationSnapshot>>(
  (ref) => PrayerLocationNotifier(ref.watch(prayerLocationServiceProvider)),
);

class PrayerLocationNotifier extends StateNotifier<AsyncValue<PrayerLocationSnapshot>> {
  PrayerLocationNotifier(this._location) : super(const AsyncValue.loading()) {
    _init();
  }

  final PrayerLocationService _location;
  StreamSubscription<PrayerLocationSnapshot>? _sub;

  Future<void> _init() async {
    await refresh();
    _sub = _location.streamLocationUpdates().listen(
      (snapshot) => state = AsyncValue.data(snapshot),
      onError: (Object e, StackTrace st) {
        state = AsyncValue.error(e, st);
      },
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_location.getCurrentLocation);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final prayerControllerProvider =
    StateNotifierProvider<PrayerController, PrayerState>((ref) {
  return PrayerController(ref);
});

class PrayerController extends StateNotifier<PrayerState> {
  PrayerController(this._ref) : super(const PrayerState()) {
    _bootstrap();
  }

  final Ref _ref;
  StreamSubscription<PrayerLocationSnapshot>? _locationSub;

  Future<void> _bootstrap() async {
    final locationService = _ref.read(prayerLocationServiceProvider);
    _locationSub = locationService.streamLocationUpdates().listen(
      (_) => refresh(forceRefresh: true),
      onError: (_, _) {},
    );
    await refresh();
  }

  Future<void> refresh({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final repo = _ref.read(prayerRepositoryProvider);
      final profile = _ref.read(userProfileProvider);
      final method = profile.prayerCalcMethod > 0
          ? profile.prayerCalcMethod
          : _ref.read(prayerCalculationMethodProvider);

      var resolved = await _resolveCoordinates(profile);
      var timings = await repo.loadDailyForCoordinates(
        latitude: resolved.latitude,
        longitude: resolved.longitude,
        calculationMethod: method,
        asrSchool: profile.asrJuristicMethod,
        forceRefresh: forceRefresh,
      );

      state = state.copyWith(
        isLoading: false,
        timings: timings,
        latitude: resolved.latitude,
        longitude: resolved.longitude,
        locationLabel: resolved.label,
        usingGps: resolved.usingGps,
        isFromCache: !forceRefresh &&
            !_ref.read(prayerCacheServiceProvider).shouldRefreshDaily(),
        clearError: true,
      );
    } catch (e, st) {
      try {
        final repo = _ref.read(prayerRepositoryProvider);
        final profile = _ref.read(userProfileProvider);
        final method = profile.prayerCalcMethod > 0
            ? profile.prayerCalcMethod
            : _ref.read(prayerCalculationMethodProvider);
        final fallback = PrayerLocationResolver.fromCity(profile.city);
        final timings = await repo.loadDailyForCoordinates(
          latitude: fallback.latitude,
          longitude: fallback.longitude,
          calculationMethod: method,
          asrSchool: profile.asrJuristicMethod,
          forceRefresh: forceRefresh,
        );
        state = state.copyWith(
          isLoading: false,
          timings: timings,
          latitude: fallback.latitude,
          longitude: fallback.longitude,
          locationLabel: '${fallback.label} (saved city)',
          usingGps: false,
          clearError: true,
        );
      } catch (_) {
        state = state.copyWith(
          isLoading: false,
          error: e,
          stackTrace: st,
        );
      }
    }
  }

  Future<({double latitude, double longitude, String label, bool usingGps})>
      _resolveCoordinates(UserProfile profile) async {
    if (profile.latitude != null && profile.longitude != null) {
      return (
        latitude: profile.latitude!,
        longitude: profile.longitude!,
        label: profile.city.isNotEmpty ? profile.city : 'Saved location',
        usingGps: false,
      );
    }

    final repo = _ref.read(prayerRepositoryProvider);
    try {
      if (!kIsWeb) {
        final gps = await repo.location.getCurrentLocation();
        return (
          latitude: gps.latitude,
          longitude: gps.longitude,
          label: profile.city.isNotEmpty
              ? '${profile.city} · GPS'
              : 'Your location · GPS',
          usingGps: true,
        );
      }
      final gps = await repo.location.getCurrentLocation();
      return (
        latitude: gps.latitude,
        longitude: gps.longitude,
        label: profile.city.isNotEmpty ? profile.city : 'Your location',
        usingGps: true,
      );
    } catch (_) {
      final city = PrayerLocationResolver.fromCity(profile.city);
      return (
        latitude: city.latitude,
        longitude: city.longitude,
        label: city.label,
        usingGps: false,
      );
    }
  }

  Future<PrayerCalendarModel?> loadMonthlyCalendar({
    int? month,
    int? year,
    bool forceRefresh = false,
  }) async {
    final lat = state.latitude;
    final lng = state.longitude;
    if (lat == null || lng == null) return null;

    final now = DateTime.now();
    final m = month ?? now.month;
    final y = year ?? now.year;
    final profile = _ref.read(userProfileProvider);
    final method = profile.prayerCalcMethod > 0
        ? profile.prayerCalcMethod
        : _ref.read(prayerCalculationMethodProvider);

    try {
      return await _ref.read(prayerRepositoryProvider).getMonthlyPrayerCalendar(
            latitude: lat,
            longitude: lng,
            calculationMethod: method,
            month: m,
            year: y,
            asrSchool: profile.asrJuristicMethod,
            forceRefresh: forceRefresh,
          );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    super.dispose();
  }
}

final prayerTimingsProvider = Provider<PrayerTimingsModel?>((ref) {
  return ref.watch(prayerControllerProvider).timings;
});

final prayerLoadingProvider = Provider<bool>((ref) {
  return ref.watch(prayerControllerProvider).isLoading;
});

final prayerErrorProvider = Provider<Object?>((ref) {
  return ref.watch(prayerControllerProvider).error;
});

final prayerSlotProvider = Provider<PrayerSlotModel?>((ref) {
  final timings = ref.watch(prayerTimingsProvider);
  if (timings == null) return null;
  return PrayerDetector.detectSlot(timings);
});

final currentPrayerProvider = Provider<PrayerName?>((ref) {
  return ref.watch(prayerSlotProvider)?.currentPrayer;
});

final nextPrayerProvider = Provider<PrayerName?>((ref) {
  return ref.watch(prayerSlotProvider)?.nextPrayer;
});

final prayerCountdownProvider =
    StreamProvider.autoDispose<PrayerCountdownState>((ref) {
  final slot = ref.watch(prayerSlotProvider);
  if (slot == null) {
    return const Stream.empty();
  }

  final controller = StreamController<PrayerCountdownState>();

  void emit() {
    final now = DateTime.now();
    final remaining = slot.remainingFrom(now);
    controller.add(
      PrayerCountdownState(
        remaining: remaining,
        formatted: PrayerCountdownFormatter.format(remaining),
        label: PrayerCountdownFormatter.untilLabel(
          remaining: remaining,
          nextPrayerName: slot.nextPrayer.apiKey,
        ),
        nextPrayer: slot.nextPrayer,
        currentPrayer: slot.currentPrayer,
      ),
    );
  }

  emit();
  final timer = Timer.periodic(const Duration(seconds: 1), (_) => emit());

  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });

  return controller.stream;
});
