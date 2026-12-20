import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// The fake cart carries the store demo's eight products. A template preview
/// shows another app's catalog, so the host hands it a lookup: a pharmacy's
/// sunscreen must price and land like a line the fake already knew.
void main() {
  test('a product the fake does not carry is priced from the app catalog', () async {
    final repo = FakeStoreCartRepository(seeded: false)
      ..productLookup = (productId) => productId == 'pp-sunscreen'
          ? (name: 'واقي شمس ٥٠', price: 120.0, old: 200.0)
          : null;

    final view = await repo.add(
      'preview-customer',
      productId: 'pp-sunscreen',
      quantity: 2,
      shipping: ShippingMethod.delivery,
    );

    expect(view.entries.single.productId, 'pp-sunscreen');
    expect(view.entries.single.name, 'واقي شمس ٥٠');
    expect(view.entries.single.unitPrice, 120);
    expect(view.entries.single.oldUnitPrice, 200);
    expect(view.entries.single.quantity, 2);
  });

  test('the lookup is asked only for what the fake does not know', () async {
    final asked = <String>[];
    final repo = FakeStoreCartRepository(seeded: false)
      ..productLookup = (productId) {
        asked.add(productId);
        return null;
      };

    // A product in the fake's own catalog never reaches the lookup.
    await repo.add(
      'preview-customer',
      productId: 'sp-air-runner',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );
    expect(asked, isEmpty);

    await expectLater(
      repo.add(
        'preview-customer',
        productId: 'pp-unknown',
        quantity: 1,
        shipping: ShippingMethod.delivery,
      ),
      throwsA(isA<StoreCartException>()),
    );
    expect(asked, ['pp-unknown']);
  });

  test('with no lookup an unknown product is still refused, as before', () async {
    final repo = FakeStoreCartRepository(seeded: false);
    await expectLater(
      repo.add(
        'preview-customer',
        productId: 'pp-sunscreen',
        quantity: 1,
        shipping: ShippingMethod.delivery,
      ),
      throwsA(isA<StoreCartException>()),
    );
  });
}
