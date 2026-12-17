import 'package:banna_app/preview_samples/preview_sample_data.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The template's demo photos ship with the app as assets. The menu, the
/// bookings home and its specialists carry them in the template preview, so a
/// dish is a dish and not a fork glyph on a grey card. An owner's own app is
/// never given one: a photo he did not set is a dish he does not sell.
void main() {
  test('the template menu shows the template dish photos', () async {
    final shown = await PreviewCatalogRepository(
      live: const FakeCatalogRepository(),
      sampleWhenEmpty: true,
    ).menuOf(FakeCatalogRepository.sampleRestaurantId);

    expect(shown.items, isNotEmpty);
    expect(
      shown.items.where((i) => (i.imageUrl ?? '').startsWith('asset:')).length,
      shown.items.length,
      reason: 'every seeded dish has its own bundled photo',
    );
    expect(shown.items.map((i) => i.name), FakeCatalogRepository.menu.items.map((i) => i.name));
  });

  test('an owner\'s own menu keeps exactly what he set', () async {
    final shown = await PreviewCatalogRepository(
      live: const FakeCatalogRepository(),
      sampleWhenEmpty: false,
    ).menuOf(FakeCatalogRepository.sampleRestaurantId);
    expect(shown.items.every((i) => i.imageUrl == null), isTrue);
  });

  test('the template bookings home shows photos on its cards', () async {
    final shown = await PreviewBookingCatalogRepository(
      live: FakeBookingCatalogRepository(),
      sampleWhenEmpty: true,
    ).home();

    expect(shown.specialties.every((s) => (s.imageUrl ?? '').isNotEmpty), isTrue);
    expect(
      shown.featuredSpecialists.every((s) => (s.imageUrl ?? '').isNotEmpty),
      isTrue,
    );
    expect(shown.nearbyVenues.every((v) => (v.imageUrl ?? '').isNotEmpty), isTrue);
    expect(shown.promo.imageUrl, isNotNull);
  });

  test('an owner\'s own bookings keep their own cards', () async {
    final shown = await PreviewBookingCatalogRepository(
      live: FakeBookingCatalogRepository(),
      sampleWhenEmpty: false,
    ).home();
    expect(shown.specialties.every((s) => s.imageUrl == null), isTrue);
    expect(shown.featuredSpecialists.every((s) => s.imageUrl == null), isTrue);
    expect(shown.nearbyVenues.every((v) => v.imageUrl == null), isTrue);
    expect(shown.promo.imageUrl, isNull);
  });
}
