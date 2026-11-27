import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeCatalogRepository', () {
    const repository = FakeCatalogRepository();

    test('serves the seeded design menu', () async {
      final menu = await repository.menuOf(
        FakeCatalogRepository.sampleRestaurantId,
      );

      expect(menu.restaurant.name, 'مطعم الشرق');
      expect(menu.categories, hasLength(6));
      expect(menu.items, hasLength(5));
      expect(menu.itemsOf('cat-burger'), hasLength(2));
    });

    test('unknown restaurant throws restaurant_not_found', () {
      expect(
        () => repository.menuOf('ghost'),
        throwsA(
          isA<CatalogException>().having(
            (e) => e.code,
            'code',
            'restaurant_not_found',
          ),
        ),
      );
    });
  });
}
