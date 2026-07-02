import 'dart:math' as math;

/// Qiblah point: the Kaaba inside Masjid al-Haram, Makkah, Saudi Arabia.
///
/// Standard reference (degrees, WGS84):
/// - Latitude: 21.4225° N  (≈ 21°25′21″)
/// - Longitude: 39.8262° E (≈ 39°49′34″)
///
/// Muslims face this direction for Salah worldwide. Bearing uses the
/// great-circle **initial bearing** formula (forward azimuth).
abstract final class KaabaCoordinates {
  static const double latitude = 21.4225;
  static const double longitude = 39.8262;

  static const String placeName = 'Kaaba · Masjid al-Haram';
  static const String cityCountry = 'Makkah, Saudi Arabia';

  static String formatLat(double degrees) {
    final dir = degrees >= 0 ? 'N' : 'S';
    return '${degrees.abs().toStringAsFixed(4)}° $dir';
  }

  static String formatLon(double degrees) {
    final dir = degrees >= 0 ? 'E' : 'W';
    return '${degrees.abs().toStringAsFixed(4)}° $dir';
  }
}

/// Great-circle initial bearing from user → Kaaba (0–360°, clockwise from true North).
///
/// Formula (spherical Earth):
/// ```
/// y = sin(Δλ) · cos(φ₂)
/// x = cos(φ₁)·sin(φ₂) − sin(φ₁)·cos(φ₂)·cos(Δλ)
/// θ = atan2(y, x)   // degrees, normalized to [0, 360)
/// ```
/// φ₁, φ₂ = user & Kaaba latitude (radians); Δλ = Kaaba lon − user lon (radians).
double calculateQiblaBearing({
  required double latitude,
  required double longitude,
}) {
  final lat1 = latitude * math.pi / 180;
  final lat2 = KaabaCoordinates.latitude * math.pi / 180;
  final dLon = (KaabaCoordinates.longitude - longitude) * math.pi / 180;

  final y = math.sin(dLon) * math.cos(lat2);
  final x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);

  final bearing = math.atan2(y, x) * 180 / math.pi;
  return normalizeBearingDegrees(bearing);
}

/// Arrow on compass dial: how far to rotate from phone top toward Qibla.
/// `qiblaBearing − deviceHeading`, wrapped to 0–360°.
double qiblaArrowRotationDegrees({
  required double qiblaBearing,
  required double deviceHeading,
}) {
  return normalizeBearingDegrees(qiblaBearing - deviceHeading);
}

double normalizeBearingDegrees(double degrees) {
  return (degrees % 360 + 360) % 360;
}

/// Short compass label (e.g. NNE).
String bearingToCardinal(double degrees) {
  const labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  final index = ((degrees + 22.5) % 360 / 45).floor();
  return labels[index];
}

/// Smoothest rotation when angles wrap 0/360.
double lerpAngleDegrees(double from, double to, double t) {
  var delta = (to - from) % 360;
  if (delta > 180) delta -= 360;
  if (delta < -180) delta += 360;
  return (from + delta * t) % 360;
}

/// Difference between two bearings (0–180).
double angleDifference(double a, double b) {
  var d = (a - b).abs() % 360;
  if (d > 180) d = 360 - d;
  return d;
}
