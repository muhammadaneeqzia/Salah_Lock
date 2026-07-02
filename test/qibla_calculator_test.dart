import 'package:flutter_test/flutter_test.dart';
import 'package:nimazapp/features/qibla/services/qibla_api_service.dart';
import 'package:nimazapp/features/qibla/utils/qibla_calculator.dart';

void main() {
  group('calculateQiblaBearing', () {
    test('from Karachi matches Aladhan API (~267.7°)', () async {
      final local = calculateQiblaBearing(
        latitude: 24.8607,
        longitude: 67.0011,
      );
      final api = await QiblaApiService.fetchQiblaDirection(
        latitude: 24.8607,
        longitude: 67.0011,
      );
      expect(api, isNotNull);
      expect(api!, closeTo(267.74, 1.5));
      expect(local, closeTo(api, 2.0));
    });

    test('from London faces southeast', () {
      final bearing = calculateQiblaBearing(
        latitude: 51.5074,
        longitude: -0.1278,
      );
      expect(bearing, greaterThan(110));
      expect(bearing, lessThan(130));
    });

    test('normalizeBearing wraps negative angles', () {
      expect(normalizeBearingDegrees(-50), 310);
      expect(normalizeBearingDegrees(370), 10);
    });

    test('arrow rotation is bearing minus heading', () {
      expect(
        qiblaArrowRotationDegrees(qiblaBearing: 270, deviceHeading: 90),
        180,
      );
      expect(
        qiblaArrowRotationDegrees(qiblaBearing: 100, deviceHeading: 150),
        310,
      );
    });
  });
}
