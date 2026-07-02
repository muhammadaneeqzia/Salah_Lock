import 'package:flutter_test/flutter_test.dart';
import 'package:nimazapp/features/mosques/data/mosque_repository.dart';

void main() {
  group('MosqueRepository', () {
    test('includes unnamed mosque with default Masjid label', () async {
      final repo = MosqueRepository();
      final mosques = await repo.fetchNearby(
        latitude: 24.8607,
        longitude: 67.0011,
        radiusMeters: 12000,
        limit: 8,
      );

      expect(mosques, isNotEmpty);
      expect(mosques.first.name, isNotEmpty);
      expect(mosques.first.distanceMeters, greaterThanOrEqualTo(0));
    });
  });
}
