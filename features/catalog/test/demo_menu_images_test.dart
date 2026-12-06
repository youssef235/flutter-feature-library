import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The demo menu the previews show ships with a generated placeholder image
/// per item, so a template preview never shows a row of empty picture boxes.
void main() {
  test('every demo menu item carries its own placeholder image', () async {
    final menu = await FakeCatalogRepository().menuOf(
      FakeCatalogRepository.sampleRestaurantId,
    );
    expect(menu.items, isNotEmpty);
    final paths = <String>{};
    for (final item in menu.items) {
      final url = item.imageUrl;
      expect(url, isNotNull, reason: item.id);
      expect(url, startsWith('asset:assets/placeholders/'), reason: item.id);
      expect(url, endsWith('.png'), reason: item.id);
      paths.add(url!);
    }
    expect(paths.length, menu.items.length, reason: 'no shared image');
  });
}
