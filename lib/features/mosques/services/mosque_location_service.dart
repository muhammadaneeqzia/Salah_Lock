import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nimazapp/db/auth/providers/user_profile_provider.dart';
import 'package:nimazapp/db/prayer/providers/prayer_providers.dart';
import 'package:nimazapp/db/prayer/utils/prayer_location_resolver.dart';

enum MosqueLocationSource { gps, prayerTimes, profile, city }

class MosqueSearchLocation {
  const MosqueSearchLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.source,
  });

  final double latitude;
  final double longitude;
  final String label;
  final MosqueLocationSource source;
}

/// Resolves where to search for mosques — same priority as prayer times.
class MosqueLocationService {
  const MosqueLocationService();

  static const _emulatorLat = 37.4219983;
  static const _emulatorLon = -122.084;

  Future<MosqueSearchLocation> resolve(Ref ref) async {
    final profile = ref.read(userProfileProvider);
    final prayer = ref.read(prayerControllerProvider);

    Position? gps;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        gps = null;
      } else if (await Geolocator.isLocationServiceEnabled()) {
        gps = await _tryGps();
      }
    } catch (_) {
      gps = null;
    }

    if (gps != null && !_isBadGps(gps)) {
      return MosqueSearchLocation(
        latitude: gps.latitude,
        longitude: gps.longitude,
        label: 'Your GPS location',
        source: MosqueLocationSource.gps,
      );
    }

    if (prayer.latitude != null && prayer.longitude != null) {
      return MosqueSearchLocation(
        latitude: prayer.latitude!,
        longitude: prayer.longitude!,
        label: prayer.locationLabel.isNotEmpty
            ? prayer.locationLabel
            : 'Prayer times location',
        source: MosqueLocationSource.prayerTimes,
      );
    }

    if (profile.latitude != null && profile.longitude != null) {
      return MosqueSearchLocation(
        latitude: profile.latitude!,
        longitude: profile.longitude!,
        label: profile.city.isNotEmpty ? profile.city : 'Saved profile location',
        source: MosqueLocationSource.profile,
      );
    }

    final city = PrayerLocationResolver.fromCity(profile.city);
    return MosqueSearchLocation(
      latitude: city.latitude,
      longitude: city.longitude,
      label: city.label,
      source: MosqueLocationSource.city,
    );
  }

  Future<Position?> _tryGps() async {
    const attempts = [
      LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 15),
      ),
      LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    ];

    for (final settings in attempts) {
      try {
        return await Geolocator.getCurrentPosition(locationSettings: settings);
      } catch (_) {
        continue;
      }
    }
    return Geolocator.getLastKnownPosition();
  }

  bool _isBadGps(Position p) {
    if (p.latitude.abs() < 0.01 && p.longitude.abs() < 0.01) return true;

    final nearEmulator = (p.latitude - _emulatorLat).abs() < 0.05 &&
        (p.longitude - _emulatorLon).abs() < 0.05;
    if (nearEmulator) return true;

    return false;
  }
}

final mosqueLocationServiceProvider =
    Provider<MosqueLocationService>((ref) => const MosqueLocationService());
