import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nimazapp/features/mosques/data/mosque_model.dart';
import 'package:nimazapp/features/mosques/data/mosque_repository.dart';
import 'package:nimazapp/features/mosques/services/mosque_location_service.dart';

class MosquesState {
  const MosquesState({
    this.isLoading = false,
    this.mosques = const [],
    this.userLat,
    this.userLon,
    this.locationLabel,
    this.locationSource,
    this.error,
    this.selectedId,
  });

  final bool isLoading;
  final List<NearbyMosque> mosques;
  final double? userLat;
  final double? userLon;
  final String? locationLabel;
  final MosqueLocationSource? locationSource;
  final String? error;
  final String? selectedId;

  MosquesState copyWith({
    bool? isLoading,
    List<NearbyMosque>? mosques,
    double? userLat,
    double? userLon,
    String? locationLabel,
    MosqueLocationSource? locationSource,
    String? error,
    String? selectedId,
    bool clearError = false,
    bool clearSelection = false,
  }) {
    return MosquesState(
      isLoading: isLoading ?? this.isLoading,
      mosques: mosques ?? this.mosques,
      userLat: userLat ?? this.userLat,
      userLon: userLon ?? this.userLon,
      locationLabel: locationLabel ?? this.locationLabel,
      locationSource: locationSource ?? this.locationSource,
      error: clearError ? null : (error ?? this.error),
      selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
    );
  }
}

class MosquesNotifier extends StateNotifier<MosquesState> {
  MosquesNotifier(this._repo, this._ref) : super(const MosquesState());

  final MosqueRepository _repo;
  final Ref _ref;

  Future<void> load({int radiusMeters = 15000}) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final location = await _ref.read(mosqueLocationServiceProvider).resolve(_ref);

      final mosques = await _repo.fetchNearby(
        latitude: location.latitude,
        longitude: location.longitude,
        radiusMeters: radiusMeters,
      );

      final radiusKm = (radiusMeters / 1000).toStringAsFixed(
        radiusMeters % 1000 == 0 ? 0 : 1,
      );

      state = state.copyWith(
        isLoading: false,
        mosques: mosques,
        userLat: location.latitude,
        userLon: location.longitude,
        locationLabel: location.label,
        locationSource: location.source,
        clearError: true,
        error: mosques.isEmpty
            ? 'No masjids within $radiusKm km. Try 20 km or check your city in Profile.'
            : null,
      );
    } on LocationServiceDisabledException {
      state = state.copyWith(
        isLoading: false,
        error: 'Turn on GPS, or set your city in Profile → Edit profile.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not load masjids. Check internet and try again.',
      );
    }
  }

  void selectMosque(String? id) {
    state = state.copyWith(selectedId: id, clearSelection: id == null);
  }
}

final mosqueRepositoryProvider = Provider((ref) => const MosqueRepository());

final mosquesProvider =
    StateNotifierProvider.autoDispose<MosquesNotifier, MosquesState>((ref) {
  return MosquesNotifier(ref.watch(mosqueRepositoryProvider), ref);
});
