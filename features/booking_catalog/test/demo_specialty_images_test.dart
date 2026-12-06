import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The demo booking home ships a generated placeholder image per specialty,
/// so the preview's specialty row is not a line of empty picture boxes.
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
}
