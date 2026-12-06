import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The demo menu carries no bitmap art: the old placeholder pictures were a
/// gradient disc with flat food art, which reads as the previous design even
/// inside the Atelier layout. The dish row draws its own hairline slot when
/// there is no photo, so the demo stays in the same language in light and dark.
void main() {
  test('the demo menu ships no placeholder bitmaps', () async {
    final menu = await FakeCatalogRepository().menuOf(
      FakeCatalogRepository.sampleRestaurantId,
    );
    expect(menu.items, isNotEmpty);
    for (final item in menu.items) {
      expect(item.imageUrl, isNull, reason: item.id);
    }
  });
}
