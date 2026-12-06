import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The demo booking home ships a generated placeholder image for every card
/// the preview draws, so no row is a line of empty picture boxes.
void main() {
  test('every demo specialty carries its own placeholder image', () async {
    final home = await FakeBookingCatalogRepository().home();
    expect(home.specialties, isNotEmpty);
    final paths = <String>{};
    for (final s in home.specialties) {
      final url = s.imageUrl;
      expect(url, isNotNull, reason: s.id);
      expect(url, startsWith('asset:assets/placeholders/'), reason: s.id);
      expect(url, endsWith('.png'), reason: s.id);
      paths.add(url!);
    }
    expect(paths.length, home.specialties.length, reason: 'no shared image');
  });

  test('every nearby venue carries its own placeholder image', () async {
    final home = await FakeBookingCatalogRepository().home();
    expect(home.nearbyVenues, isNotEmpty);
    final paths = <String>{};
    for (final v in home.nearbyVenues) {
      final url = v.imageUrl;
      expect(url, isNotNull, reason: v.id);
      expect(url, startsWith('asset:assets/placeholders/'), reason: v.id);
      paths.add(url!);
    }
    expect(paths.length, home.nearbyVenues.length, reason: 'no shared image');
  });

  test('the promo banner has its own placeholder artwork', () async {
    final home = await FakeBookingCatalogRepository().home();
    final url = home.promo.imageUrl;
    expect(url, startsWith('asset:assets/placeholders/promo-'));
    expect(url, endsWith('.png'));
  });
}
