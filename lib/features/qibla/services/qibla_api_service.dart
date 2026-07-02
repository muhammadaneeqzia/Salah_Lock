import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nimazapp/db/prayer/constants/prayer_api_constants.dart';
import 'package:nimazapp/features/qibla/utils/qibla_calculator.dart';

/// Qibla direction from [Aladhan API](https://api.aladhan.com/v1/qibla/{lat}/{lon}).
abstract final class QiblaApiService {
  static Future<double?> fetchQiblaDirection({
    required double latitude,
    required double longitude,
  }) async {
    final lat = latitude.toStringAsFixed(6);
    final lon = longitude.toStringAsFixed(6);
    final url = Uri.parse('${PrayerApiConstants.baseUrl}/qibla/$lat/$lon');

    try {
      final response = await http
          .get(url)
          .timeout(PrayerApiConstants.connectTimeout);

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['code'] != 200) return null;

      final data = json['data'] as Map<String, dynamic>?;
      final direction = (data?['direction'] as num?)?.toDouble();
      if (direction == null) return null;

      return normalizeBearingDegrees(direction);
    } catch (_) {
      return null;
    }
  }
}
