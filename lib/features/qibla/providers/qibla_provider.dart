import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nimazapp/features/qibla/services/compass_heading_service.dart';
import 'package:nimazapp/features/qibla/services/qibla_api_service.dart';
import 'package:nimazapp/features/qibla/utils/qibla_calculator.dart';
import 'package:nimazapp/features/qibla/utils/qibla_platform.dart';

enum QiblaBearingSource { aladhan, local }

const defaultLatitude = 24.8607;
const defaultLongitude = 67.0011;
const defaultLocationLabel = 'Karachi, Pakistan (default)';

class QiblaState {
  const QiblaState({
    this.heading,
    this.qiblaBearing,
    this.latitude = defaultLatitude,
    this.longitude = defaultLongitude,
    this.locationLabel = defaultLocationLabel,
    this.usingDefaultLocation = true,
    this.compassAvailable = true,
    this.compassMode = QiblaCompassMode.live,
    this.locationReady = false,
    this.isLoadingLocation = false,
    this.errorMessage,
    this.distanceToKaabaKm,
    this.bearingSource = QiblaBearingSource.local,
    this.isWeb = false,
  });

  final double? heading;
  final double? qiblaBearing;
  final double latitude;
  final double longitude;
  final String locationLabel;
  final bool usingDefaultLocation;
  final bool compassAvailable;
  final QiblaCompassMode compassMode;
  final bool locationReady;
  final bool isLoadingLocation;
  final String? errorMessage;
  final double? distanceToKaabaKm;
  final QiblaBearingSource bearingSource;
  final bool isWeb;

  double? get qiblaRotationDegrees {
    if (qiblaBearing == null) return null;
    if (compassMode == QiblaCompassMode.staticBearing) {
      return qiblaBearing;
    }
    if (heading == null) return null;
    return qiblaArrowRotationDegrees(
      qiblaBearing: qiblaBearing!,
      deviceHeading: heading!,
    );
  }

  bool get isAligned {
    final rot = qiblaRotationDegrees;
    if (rot == null || compassMode != QiblaCompassMode.live) return false;
    return angleDifference(rot, 0) < 6;
  }

  bool get showLiveCompass =>
      compassMode == QiblaCompassMode.live && heading != null;

  QiblaState copyWith({
    double? heading,
    double? qiblaBearing,
    double? latitude,
    double? longitude,
    String? locationLabel,
    bool? usingDefaultLocation,
    bool? compassAvailable,
    QiblaCompassMode? compassMode,
    bool? locationReady,
    bool? isLoadingLocation,
    String? errorMessage,
    double? distanceToKaabaKm,
    QiblaBearingSource? bearingSource,
    bool clearError = false,
  }) {
    return QiblaState(
      heading: heading ?? this.heading,
      qiblaBearing: qiblaBearing ?? this.qiblaBearing,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationLabel: locationLabel ?? this.locationLabel,
      usingDefaultLocation: usingDefaultLocation ?? this.usingDefaultLocation,
      compassAvailable: compassAvailable ?? this.compassAvailable,
      compassMode: compassMode ?? this.compassMode,
      locationReady: locationReady ?? this.locationReady,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      distanceToKaabaKm: distanceToKaabaKm ?? this.distanceToKaabaKm,
      bearingSource: bearingSource ?? this.bearingSource,
      isWeb: isWeb,
    );
  }
}

enum QiblaCompassMode { live, staticBearing, unavailable }

class QiblaNotifier extends StateNotifier<QiblaState> {
  QiblaNotifier() : super(QiblaState(isWeb: qiblaIsWeb)) {
    _init();
  }

  CompassHeadingService? _compassService;
  StreamSubscription<double>? _headingSub;

  Future<void> _init() async {
    state = state.copyWith(locationReady: true);
    await _applyPosition(
      defaultLatitude,
      defaultLongitude,
      defaultLocationLabel,
      usingDefault: true,
    );

    await _loadLocation();
    _startCompass();
  }

  Future<void> refreshLocation() => _loadLocation();

  Future<void> _loadLocation() async {
    state = state.copyWith(isLoadingLocation: true, clearError: true);

    try {
      if (qiblaIsWeb) {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          await Geolocator.requestPermission();
        }
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          _useDefaultLocation(
            qiblaIsWeb
                ? 'Allow location in the browser address bar (lock icon).'
                : 'Location permission denied. Enable GPS for accurate Qibla.',
          );
          return;
        }

        if (!await Geolocator.isLocationServiceEnabled()) {
          _useDefaultLocation(
            'Turn on GPS / Location in phone settings.',
          );
          return;
        }
      }

      var position = await Geolocator.getLastKnownPosition();
      position ??= await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: qiblaIsWeb ? 15 : 20),
        ),
      );

      await _setFromPosition(position);
    } catch (_) {
      _useDefaultLocation(
        qiblaIsWeb
            ? 'Allow location in the browser, then tap Refresh.'
            : 'Could not read GPS. Showing default location.',
      );
    }
  }

  Future<void> _useDefaultLocation(String message) async {
    await _applyPosition(
      defaultLatitude,
      defaultLongitude,
      defaultLocationLabel,
      usingDefault: true,
    );
    state = state.copyWith(
      isLoadingLocation: false,
      locationReady: true,
      errorMessage: message,
    );
  }

  Future<void> _setFromPosition(Position position) async {
    final lat = position.latitude;
    final lon = position.longitude;
    final label = await _resolvePlaceName(lat, lon);

    await _applyPosition(lat, lon, label, usingDefault: false);
    state = state.copyWith(
      isLoadingLocation: false,
      locationReady: true,
      clearError: true,
    );
  }

  Future<void> _applyPosition(
    double lat,
    double lon,
    String label, {
    required bool usingDefault,
  }) async {
    final apiBearing = await QiblaApiService.fetchQiblaDirection(
      latitude: lat,
      longitude: lon,
    );
    final localBearing = calculateQiblaBearing(latitude: lat, longitude: lon);
    final bearing = apiBearing ?? localBearing;
    final source =
        apiBearing != null ? QiblaBearingSource.aladhan : QiblaBearingSource.local;

    final distance = Geolocator.distanceBetween(
      lat,
      lon,
      KaabaCoordinates.latitude,
      KaabaCoordinates.longitude,
    );

    state = state.copyWith(
      latitude: lat,
      longitude: lon,
      locationLabel: label,
      qiblaBearing: bearing,
      bearingSource: source,
      usingDefaultLocation: usingDefault,
      distanceToKaabaKm: distance / 1000,
    );
  }

  Future<String> _resolvePlaceName(double lat, double lon) async {
    try {
      final marks = await placemarkFromCoordinates(lat, lon);
      if (marks.isEmpty) {
        return '${lat.toStringAsFixed(4)}°, ${lon.toStringAsFixed(4)}°';
      }
      final p = marks.first;
      final parts = <String>[
        if (p.locality != null && p.locality!.isNotEmpty) p.locality!,
        if (p.subAdministrativeArea != null &&
            p.subAdministrativeArea!.isNotEmpty &&
            p.subAdministrativeArea != p.locality)
          p.subAdministrativeArea!,
        if (p.country != null && p.country!.isNotEmpty) p.country!,
      ];
      if (parts.isNotEmpty) return parts.join(', ');
      return '${lat.toStringAsFixed(4)}°, ${lon.toStringAsFixed(4)}°';
    } catch (_) {
      return '${lat.toStringAsFixed(4)}°, ${lon.toStringAsFixed(4)}°';
    }
  }

  void _startCompass() {
    _compassService = CompassHeadingService(
      smoothingFactor: qiblaIsWeb ? 0.18 : 0.12,
    );
    _compassService!.start();

    _headingSub = _compassService!.stream.listen(
      (heading) {
        state = state.copyWith(
          heading: heading,
          compassAvailable: true,
          compassMode: QiblaCompassMode.live,
          clearError: state.errorMessage?.contains('Calibrating') == true ||
              state.errorMessage?.contains('compass') == true,
        );
      },
      onError: (_) => _enableStaticCompass(
        'Compass unavailable. Showing Qibla direction from your location.',
      ),
    );

    Future<void>.delayed(Duration(seconds: qiblaIsWeb ? 5 : 8), () {
      if (state.heading == null && mounted) {
        _enableStaticCompass(
          qiblaIsWeb
              ? 'Live compass needs HTTPS + phone tilt. Showing Qibla angle on the dial.'
              : 'Move phone in a figure-8 to calibrate the compass.',
        );
      }
    });
  }

  void _enableStaticCompass(String message) {
    state = state.copyWith(
      compassMode: QiblaCompassMode.staticBearing,
      heading: 0,
      compassAvailable: true,
      errorMessage: message,
    );
  }

  /// Opens device location settings (mobile only). Returns false on web.
  Future<bool> openLocationSettings() async {
    if (!qiblaCanOpenLocationSettings) return false;
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _headingSub?.cancel();
    _compassService?.dispose();
    super.dispose();
  }
}

final qiblaProvider =
    StateNotifierProvider.autoDispose<QiblaNotifier, QiblaState>((ref) {
  return QiblaNotifier();
});
