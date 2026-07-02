import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:nimazapp/features/mosques/data/mosque_model.dart';

/// Nearby masjids from OpenStreetMap Overpass + Nominatim (free, no API key).
class MosqueRepository {
  const MosqueRepository();

  static const _overpassEndpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];

  static const _defaultName = 'Masjid';
  static const _httpHeaders = {
    'User-Agent': 'SalahLock/1.0 (nimazapp; mosque-finder)',
    'Accept': 'application/json',
  };

  Future<List<NearbyMosque>> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 15000,
    int limit = 40,
  }) async {
    final merged = <String, NearbyMosque>{};

    for (final fetcher in [
      () => _fetchOverpass(latitude, longitude, radiusMeters, limit * 2),
      () => _fetchNominatim(latitude, longitude, radiusMeters, limit),
    ]) {
      try {
        for (final m in await fetcher()) {
          merged[m.id] = m;
        }
      } catch (_) {
        continue;
      }
      if (merged.length >= limit) break;
    }

    if (merged.isEmpty) {
      throw Exception('No masjids found in map data for this area.');
    }

    final list = merged.values.toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return list.take(limit).toList();
  }

  Future<List<NearbyMosque>> _fetchOverpass(
    double latitude,
    double longitude,
    int radiusMeters,
    int fetchLimit,
  ) async {
    final query = '''
[out:json][timeout:45];
(
  nwr["amenity"="mosque"](around:$radiusMeters,$latitude,$longitude);
  nwr["building"="mosque"](around:$radiusMeters,$latitude,$longitude);
  nwr["amenity"="place_of_worship"](around:$radiusMeters,$latitude,$longitude);
);
out center $fetchLimit;
''';

    Object? lastError;
    for (final endpoint in _overpassEndpoints) {
      try {
        final json = await _postOverpass(endpoint, query);
        return _parseOverpass(
          json: json,
          userLat: latitude,
          userLon: longitude,
        );
      } catch (e) {
        lastError = e;
      }
    }
    throw Exception(lastError?.toString() ?? 'Overpass failed');
  }

  Future<List<NearbyMosque>> _fetchNominatim(
    double latitude,
    double longitude,
    int radiusMeters,
    int limit,
  ) async {
    final uri = Uri.https(
      'nominatim.openstreetmap.org',
      '/search',
      {
        'format': 'jsonv2',
        'q': 'mosque masjid',
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'limit': limit.toString(),
        'addressdetails': '1',
      },
    );

    final response = await http
        .get(uri, headers: _httpHeaders)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Nominatim ${response.statusCode}');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    final mosques = <NearbyMosque>[];
    var unnamed = 0;

    for (final raw in list) {
      if (raw is! Map<String, dynamic>) continue;
      final lat = double.tryParse(raw['lat']?.toString() ?? '');
      final lon = double.tryParse(raw['lon']?.toString() ?? '');
      if (lat == null || lon == null) continue;

      final distance =
          Geolocator.distanceBetween(latitude, longitude, lat, lon);
      if (distance > radiusMeters) continue;

      final name = _readNominatimName(raw, unnamedIndex: unnamed);
      if (name == _defaultName) unnamed++;

      final osmType = raw['osm_type']?.toString() ?? 'node';
      final osmId = raw['osm_id']?.toString() ?? raw['place_id']?.toString() ?? '';
      final id = 'nom_${osmType}_$osmId';

      mosques.add(
        NearbyMosque(
          id: id,
          name: name,
          latitude: lat,
          longitude: lon,
          distanceMeters: distance,
          address: _readNominatimAddress(raw),
        ),
      );
    }

    return mosques;
  }

  Future<Map<String, dynamic>> _postOverpass(
    String endpoint,
    String query,
  ) async {
    final response = await http
        .post(
          Uri.parse(endpoint),
          body: {'data': query},
          headers: {
            ..._httpHeaders,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
        )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode != 200) {
      throw Exception('Overpass ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body.trim());
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid Overpass JSON');
    }
    if (decoded.containsKey('remark')) {
      throw Exception(decoded['remark'].toString());
    }
    return decoded;
  }

  List<NearbyMosque> _parseOverpass({
    required Map<String, dynamic> json,
    required double userLat,
    required double userLon,
  }) {
    final elements = json['elements'] as List<dynamic>? ?? [];
    final mosques = <NearbyMosque>[];
    var unnamed = 0;

    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;

      final lat = _readLat(raw);
      final lon = _readLon(raw);
      if (lat == null || lon == null) continue;

      final tags = raw['tags'] as Map<String, dynamic>? ?? {};
      if (_shouldSkip(tags)) continue;

      final id = '${raw['type']}_${raw['id']}';
      final name = _readName(tags, unnamedIndex: unnamed);
      if (name == _defaultName) unnamed++;

      mosques.add(
        NearbyMosque(
          id: id,
          name: name,
          latitude: lat,
          longitude: lon,
          distanceMeters: Geolocator.distanceBetween(userLat, userLon, lat, lon),
          address: _readAddress(tags),
        ),
      );
    }

    return _dedupeByProximity(mosques);
  }

  List<NearbyMosque> _dedupeByProximity(List<NearbyMosque> input) {
    final out = <NearbyMosque>[];
    for (final m in input) {
      final duplicate = out.any(
        (o) =>
            Geolocator.distanceBetween(
              o.latitude,
              o.longitude,
              m.latitude,
              m.longitude,
            ) <
            45,
      );
      if (!duplicate) out.add(m);
    }
    return out;
  }

  bool _shouldSkip(Map<String, dynamic> tags) {
    final religion = tags['religion']?.toString().toLowerCase();
    if (religion == null) return false;
    const nonMuslim = {
      'christian',
      'buddhist',
      'hindu',
      'jewish',
      'sikh',
      'taoist',
    };
    return nonMuslim.contains(religion);
  }

  double? _readLat(Map<String, dynamic> el) {
    if (el['lat'] != null) return (el['lat'] as num).toDouble();
    final center = el['center'] as Map<String, dynamic>?;
    if (center?['lat'] != null) return (center!['lat'] as num).toDouble();
    return null;
  }

  double? _readLon(Map<String, dynamic> el) {
    if (el['lon'] != null) return (el['lon'] as num).toDouble();
    final center = el['center'] as Map<String, dynamic>?;
    if (center?['lon'] != null) return (center!['lon'] as num).toDouble();
    return null;
  }

  String _readName(Map<String, dynamic> tags, {required int unnamedIndex}) {
    const keys = [
      'name',
      'name:en',
      'name:ur',
      'name:ar',
      'official_name',
      'alt_name',
      'short_name',
    ];
    for (final key in keys) {
      final value = tags[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    if (unnamedIndex > 0) return '$_defaultName ${unnamedIndex + 1}';
    return _defaultName;
  }

  String _readNominatimName(Map<String, dynamic> raw, {required int unnamedIndex}) {
    final display = raw['display_name']?.toString() ?? '';
    final name = raw['name']?.toString().trim();
    if (name != null && name.isNotEmpty) return name;
    if (display.isNotEmpty) {
      final first = display.split(',').first.trim();
      if (first.isNotEmpty && first.length < 80) return first;
    }
    if (unnamedIndex > 0) return '$_defaultName ${unnamedIndex + 1}';
    return _defaultName;
  }

  String? _readAddress(Map<String, dynamic> tags) {
    final parts = <String>[
      if (tags['addr:street'] != null) tags['addr:street'].toString(),
      if (tags['addr:suburb'] != null) tags['addr:suburb'].toString(),
      if (tags['addr:city'] != null) tags['addr:city'].toString(),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  String? _readNominatimAddress(Map<String, dynamic> raw) {
    final addr = raw['address'] as Map<String, dynamic>?;
    if (addr == null) return null;
    final parts = <String>[
      if (addr['road'] != null) addr['road'].toString(),
      if (addr['suburb'] != null) addr['suburb'].toString(),
      if (addr['city'] != null) addr['city'].toString(),
      if (addr['town'] != null) addr['town'].toString(),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }
}
