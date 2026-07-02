import 'package:nimazapp/db/prayer/api/prayer_api_exception.dart';
import 'package:nimazapp/db/prayer/api/prayer_dio_client.dart';
import 'package:nimazapp/db/prayer/constants/prayer_api_constants.dart';
import 'package:nimazapp/db/prayer/models/prayer_calendar_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_timings_model.dart';

class PrayerApiService {
  const PrayerApiService(this._client);

  final PrayerDioClient _client;

  Future<PrayerTimingsModel> getDailyPrayerTimes({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    int? asrSchool,
  }) async {
    final params = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'method': calculationMethod,
    };
    if (asrSchool != null && asrSchool > 0) {
      params['school'] = asrSchool;
    }
    final response = await _client.get(
      PrayerApiConstants.timingsPath,
      queryParameters: params,
    );

    return _parseTimingsResponse(response.data);
  }

  Future<PrayerCalendarModel> getMonthlyPrayerCalendar({
    required double latitude,
    required double longitude,
    required int calculationMethod,
    required int month,
    required int year,
    int? asrSchool,
  }) async {
    final params = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'method': calculationMethod,
      'month': month,
      'year': year,
    };
    if (asrSchool != null && asrSchool > 0) {
      params['school'] = asrSchool;
    }
    final response = await _client.get(
      PrayerApiConstants.calendarPath,
      queryParameters: params,
    );

    return _parseCalendarResponse(
      response.data,
      month: month,
      year: year,
      latitude: latitude,
      longitude: longitude,
      calculationMethod: calculationMethod,
    );
  }

  PrayerTimingsModel _parseTimingsResponse(Map<String, dynamic>? json) {
    if (json == null) {
      throw const PrayerApiException(
        'Empty response from prayer API',
        type: PrayerApiFailureType.parse,
      );
    }

    final code = json['code'];
    if (code != null && code != 200) {
      throw PrayerApiException(
        json['status']?.toString() ?? 'API error',
        type: PrayerApiFailureType.server,
        statusCode: code is int ? code : int.tryParse('$code'),
      );
    }

    try {
      return PrayerTimingsModel.fromJson(json);
    } catch (e) {
      throw PrayerApiException(
        'Failed to parse prayer timings',
        type: PrayerApiFailureType.parse,
        cause: e,
      );
    }
  }

  PrayerCalendarModel _parseCalendarResponse(
    Map<String, dynamic>? json, {
    required int month,
    required int year,
    required double latitude,
    required double longitude,
    required int calculationMethod,
  }) {
    if (json == null) {
      throw const PrayerApiException(
        'Empty calendar response',
        type: PrayerApiFailureType.parse,
      );
    }

    final code = json['code'];
    if (code != null && code != 200) {
      throw PrayerApiException(
        json['status']?.toString() ?? 'API error',
        type: PrayerApiFailureType.server,
        statusCode: code is int ? code : int.tryParse('$code'),
      );
    }

    try {
      return PrayerCalendarModel.fromApiJson(
        json,
        month: month,
        year: year,
        latitude: latitude,
        longitude: longitude,
        calculationMethod: calculationMethod,
      );
    } catch (e) {
      throw PrayerApiException(
        'Failed to parse prayer calendar',
        type: PrayerApiFailureType.parse,
        cause: e,
      );
    }
  }
}
