/// The preview's cart has to survive a reload: the customer adds a line,
/// refreshes, and the line is still there with its quantity.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lines and quantities survive a new repository over the same store', () async {
    final storage = InMemoryKeyValueStore();
    final first = FakeStoreCartRepository(seeded: false, storage: storage);
    await first.add(
      'preview',
      productId: 'sp-luna-watch',
      quantity: 2,
      shipping: ShippingMethod.delivery,
    );
    await first.add(
      'preview',
      productId: 'sp-oversize-tee',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );

    // A reload builds a brand new feature and repository.
    final second = FakeStoreCartRepository(seeded: false, storage: storage);
    final view = await second.view('preview', ShippingMethod.delivery);
    expect(view.entries.length, 2);
    expect(
      view.entries.firstWhere((e) => e.productId == 'sp-luna-watch').quantity,
      2,
    );
    expect(view.subtotal, greaterThan(0));

    // And the next add gets a fresh id, not a reused one.
    final after = await second.add(
      'preview',
      productId: 'sp-air-runner',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );
    expect(after.entries.map((e) => e.id).toSet().length, 3);
  });

  test('removing a line is remembered too', () async {
    final storage = InMemoryKeyValueStore();
    final first = FakeStoreCartRepository(seeded: false, storage: storage);
    final added = await first.add(
      'preview',
      productId: 'sp-luna-watch',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );
    await first.remove(
      'preview',
      added.entries.first.id,
      ShippingMethod.delivery,
    );
    final second = FakeStoreCartRepository(seeded: false, storage: storage);
    final view = await second.view('preview', ShippingMethod.delivery);
    expect(view.entries, isEmpty);
  });

  test('a product outside the sample catalog prices from the host lookup', () async {
    final cart = FakeStoreCartRepository(
      seeded: false,
      lookup: (id) => id == 'ph-sunscreen'
          ? (name: 'واقي شمس ٥٠', price: 126, old: null)
          : null,
    );
    final view = await cart.add(
      'preview',
      productId: 'ph-sunscreen',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );
    expect(view.entries.single.name, 'واقي شمس ٥٠');
    expect(view.entries.single.unitPrice, 126);
  });
}
