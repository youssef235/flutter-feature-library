import 'package:banna_app/store_admin_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// The dashboard's banner pages read the server's own fields and nothing else:
/// a missing field is empty, never an invented value.
void main() {
  test('a banner maps the server fields it has', () {
    final b = StoreBanner.fromJson({
      'id': 'b-1',
      'imageUrl': 'https://cdn.test/a.png',
      'title': 'خصم ٢٠٪',
      'subtitle': 'على كل المنتجات',
      'position': 2,
      'target': 'store_catalog',
    });
    expect(b.id, 'b-1');
    expect(b.imageUrl, 'https://cdn.test/a.png');
    expect(b.title, 'خصم ٢٠٪');
    expect(b.subtitle, 'على كل المنتجات');
    expect(b.position, 2);
    expect(b.target, 'store_catalog');
  });

  test('a banner with missing fields is empty, never a made-up one', () {
    final b = StoreBanner.fromJson({'id': 'b-2'});
    expect(b.id, 'b-2');
    expect(b.imageUrl, isEmpty);
    expect(b.title, isEmpty);
    expect(b.position, 0);
    expect(b.target, isEmpty);
  });

  test('the older single banner reads its own fields', () {
    final legacy = StoreLegacyBanner.fromJson({
      'imageUrl': 'https://cdn.test/old.png',
      'title': 'أهلًا',
      'subtitle': 'بنر قديم',
      'ctaLabel': 'شوف',
    });
    expect(legacy.imageUrl, 'https://cdn.test/old.png');
    expect(legacy.title, 'أهلًا');
    expect(legacy.ctaLabel, 'شوف');
    expect(legacy.isEmpty, isFalse);

    // A banner with no picture is the empty state the page draws, not a frame.
    expect(StoreLegacyBanner.fromJson(const {}).isEmpty, isTrue);
  });
}
