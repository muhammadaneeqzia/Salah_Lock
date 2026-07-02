import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';

class PrayerState {
  const PrayerState({
    this.isLoading = false,
    this.timings,
    this.latitude,
    this.longitude,
    this.locationLabel = '',
    this.usingGps = false,
    this.isFromCache = false,
    this.error,
    this.stackTrace,
  });

  final bool isLoading;
  final PrayerTimingsModel? timings;
  final double? latitude;
  final double? longitude;
  final String locationLabel;
  final bool usingGps;
  final bool isFromCache;
  final Object? error;
  final StackTrace? stackTrace;

  PrayerState copyWith({
    bool? isLoading,
    PrayerTimingsModel? timings,
    double? latitude,
    double? longitude,
    String? locationLabel,
    bool? usingGps,
    bool? isFromCache,
    Object? error,
    StackTrace? stackTrace,
    bool clearError = false,
  }) {
    return PrayerState(
      isLoading: isLoading ?? this.isLoading,
      timings: timings ?? this.timings,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationLabel: locationLabel ?? this.locationLabel,
      usingGps: usingGps ?? this.usingGps,
      isFromCache: isFromCache ?? this.isFromCache,
      error: clearError ? null : (error ?? this.error),
      stackTrace: clearError ? null : (stackTrace ?? this.stackTrace),
    );
  }
}
