import 'package:geolocator/geolocator.dart';
import 'package:nimazapp/db/prayer/api/prayer_api_exception.dart';
import 'package:nimazapp/db/prayer/constants/prayer_api_constants.dart';

class PrayerLocationSnapshot {
  const PrayerLocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime timestamp;
}

class PrayerLocationService {
  Future<LocationPermission> requestLocationPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<PrayerLocationSnapshot> getCurrentLocation() async {
    final permission = await requestLocationPermission();

    if (permission == LocationPermission.denied) {
      throw const PrayerApiException(
        'Location permission denied.',
        type: PrayerApiFailureType.locationDenied,
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const PrayerApiException(
        'Location permission permanently denied. Enable it in settings.',
        type: PrayerApiFailureType.locationDeniedForever,
      );
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const PrayerApiException(
        'Location services are disabled.',
        type: PrayerApiFailureType.locationDisabled,
      );
    }

    var position = await Geolocator.getLastKnownPosition();
    position ??= await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );

    return _toSnapshot(position);
  }

  Stream<PrayerLocationSnapshot> streamLocationUpdates() async* {
    final permission = await requestLocationPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      return;
    }

    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: PrayerApiConstants.locationDistanceFilterMeters,
      ),
    ).map(_toSnapshot);
  }

  PrayerLocationSnapshot _toSnapshot(Position position) {
    return PrayerLocationSnapshot(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      timestamp: position.timestamp,
    );
  }
}
