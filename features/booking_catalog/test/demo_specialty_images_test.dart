import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The demo booking home ships no bitmap art: every card draws the Atelier
/// hairline slot instead of a generated gradient picture.
void main() {
  test('no demo specialty carries a bitmap image', () async {
    final home = await FakeBookingCatalogRepository().home();
    expect(home.specialties, isNotEmpty);
    for (final s in home.specialties) {
      expect(s.imageUrl, isNull, reason: s.id);
    }
  });

  test('no nearby venue carries a bitmap image', () async {
    final home = await FakeBookingCatalogRepository().home();
    expect(home.nearbyVenues, isNotEmpty);
    for (final v in home.nearbyVenues) {
      expect(v.imageUrl, isNull, reason: v.id);
    }
  });

  test('the promo banner carries no bitmap image', () async {
    final home = await FakeBookingCatalogRepository().home();
    expect(home.promo.imageUrl, isNull);
  });
}
