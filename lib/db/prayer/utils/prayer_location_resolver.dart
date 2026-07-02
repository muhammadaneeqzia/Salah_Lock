class ResolvedCoordinates {
  const ResolvedCoordinates({
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  final double latitude;
  final double longitude;
  final String label;
}

abstract final class PrayerLocationResolver {
  static const defaultCoords = ResolvedCoordinates(
    latitude: 24.8607,
    longitude: 67.0011,
    label: 'Karachi, Pakistan',
  );

  static const Map<String, ResolvedCoordinates> _cities = {
    'karachi': ResolvedCoordinates(
      latitude: 24.8607,
      longitude: 67.0011,
      label: 'Karachi, Pakistan',
    ),
    'lahore': ResolvedCoordinates(
      latitude: 31.5204,
      longitude: 74.3587,
      label: 'Lahore, Pakistan',
    ),
    'islamabad': ResolvedCoordinates(
      latitude: 33.6844,
      longitude: 73.0479,
      label: 'Islamabad, Pakistan',
    ),
    'rawalpindi': ResolvedCoordinates(
      latitude: 33.5651,
      longitude: 73.0169,
      label: 'Rawalpindi, Pakistan',
    ),
    'faisalabad': ResolvedCoordinates(
      latitude: 31.4504,
      longitude: 73.1350,
      label: 'Faisalabad, Pakistan',
    ),
    'multan': ResolvedCoordinates(
      latitude: 30.1575,
      longitude: 71.5249,
      label: 'Multan, Pakistan',
    ),
    'peshawar': ResolvedCoordinates(
      latitude: 34.0151,
      longitude: 71.5249,
      label: 'Peshawar, Pakistan',
    ),
    'quetta': ResolvedCoordinates(
      latitude: 30.1798,
      longitude: 66.9750,
      label: 'Quetta, Pakistan',
    ),
    'dubai': ResolvedCoordinates(
      latitude: 25.2048,
      longitude: 55.2708,
      label: 'Dubai, UAE',
    ),
    'riyadh': ResolvedCoordinates(
      latitude: 24.7136,
      longitude: 46.6753,
      label: 'Riyadh, Saudi Arabia',
    ),
    'london': ResolvedCoordinates(
      latitude: 51.5074,
      longitude: -0.1278,
      label: 'London, UK',
    ),
    'new york': ResolvedCoordinates(
      latitude: 40.7128,
      longitude: -74.0060,
      label: 'New York, USA',
    ),
  };

  static ResolvedCoordinates fromCity(String? city) {
    if (city == null || city.trim().isEmpty) return defaultCoords;
    final lower = city.toLowerCase();
    for (final entry in _cities.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return defaultCoords;
  }

  static ResolvedCoordinates fromCoordinates({
    required double latitude,
    required double longitude,
    String? label,
  }) {
    return ResolvedCoordinates(
      latitude: latitude,
      longitude: longitude,
      label: label ?? '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)}',
    );
  }
}
