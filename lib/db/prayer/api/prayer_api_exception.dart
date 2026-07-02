enum PrayerApiFailureType {
  network,
  timeout,
  locationDenied,
  locationDeniedForever,
  locationDisabled,
  server,
  parse,
  emptyCache,
  unknown,
}

class PrayerApiException implements Exception {
  const PrayerApiException(
    this.message, {
    this.type = PrayerApiFailureType.unknown,
    this.statusCode,
    this.cause,
  });

  final String message;
  final PrayerApiFailureType type;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'PrayerApiException($type): $message';
}
