import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nimazapp/db/prayer/api/prayer_api_exception.dart';
import 'package:nimazapp/db/prayer/constants/prayer_api_constants.dart';

class PrayerDioClient {
  PrayerDioClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  Dio get dio => _dio;

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: PrayerApiConstants.baseUrl,
        connectTimeout: PrayerApiConstants.connectTimeout,
        receiveTimeout: PrayerApiConstants.receiveTimeout,
        headers: {'Accept': 'application/json'},
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          logPrint: (obj) => debugPrint('[PrayerAPI] $obj'),
        ),
      );
    }

    return dio;
  }

  Future<Response<Map<String, dynamic>>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return response;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  PrayerApiException _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return PrayerApiException(
          'Request timed out. Check your connection.',
          type: PrayerApiFailureType.timeout,
          cause: e,
        );
      case DioExceptionType.connectionError:
        return PrayerApiException(
          'No internet connection.',
          type: PrayerApiFailureType.network,
          cause: e,
        );
      case DioExceptionType.badResponse:
        return PrayerApiException(
          e.response?.statusMessage ?? 'Server error',
          type: PrayerApiFailureType.server,
          statusCode: e.response?.statusCode,
          cause: e,
        );
      default:
        return PrayerApiException(
          e.message ?? 'Unexpected network error',
          type: PrayerApiFailureType.unknown,
          cause: e,
        );
    }
  }
}
