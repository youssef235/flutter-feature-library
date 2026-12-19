import 'package:banna_app/preview_samples/preview_sample_data.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// The template's seeded catalogue carries no image urls, so the preview drew
/// a grey card with a broken-image mark for every product (owner's 29 Nov
/// complaint: the preview looks empty and ugly). The template preview puts the
/// template's own photos on those cards; an owner's own app keeps exactly what
/// he uploaded.
void main() {
  test('the template preview shows the template photos', () async {
    final live = FakeStoreCatalogRepository();
    final seed = await live.home();
    expect(
      seed.newProducts.every((p) => p.imageUrl == null),
      isTrue,
      reason: 'the seed itself has no photos: this is the state being fixed',
    );

    final shown = await PreviewStoreCatalogRepository(
      live: live,
      sampleWhenEmpty: true,
    ).home();

    final withPhoto = shown.newProducts.where(
      (p) => (p.imageUrl ?? '').isNotEmpty,
    );
    expect(withPhoto, isNotEmpty);
    expect(
      shown.newProducts.length,
      seed.newProducts.length,
      reason: 'no product is added or dropped: only its photo is filled in',
    );
    expect(shown.banner, isNotNull, reason: 'a home with no banner is a gap');
    // The rest of the catalogue stays the seed's own.
    expect(
      shown.newProducts.map((p) => p.name),
      seed.newProducts.map((p) => p.name),
    );
  });

  test('an owner\'s own app keeps the products he uploaded', () async {
    final live = FakeStoreCatalogRepository();
    final shown = await PreviewStoreCatalogRepository(
      live: live,
      sampleWhenEmpty: false,
    ).home();
    expect(
      shown.newProducts.every((p) => p.imageUrl == null),
      isTrue,
      reason: 'a photo he did not upload is a product he does not sell',
    );
  });
}
