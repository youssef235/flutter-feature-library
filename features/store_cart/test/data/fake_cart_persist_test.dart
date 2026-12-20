import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// A preview's cart lives in the host's own store, so the customer's lines are
/// still there after a refresh. These two prove the fake reads and writes it.
void main() {
  ({String? Function() read, void Function(String) write}) hostStore() {
    String? saved;
    return (read: () => saved, write: (json) => saved = json);
  }

  test('a cart built in one visit is there on the next', () async {
    final store = hostStore();
    final first = FakeStoreCartRepository(
      seeded: false,
      readCartJson: store.read,
      writeCartJson: store.write,
    )..productLookup = (productId) => productId == 'pp-sunscreen'
        ? (name: 'واقي شمس ٥٠', price: 120.0, old: 200.0)
        : null;

    await first.add(
      'preview-customer',
      productId: 'pp-sunscreen',
      quantity: 2,
      shipping: ShippingMethod.delivery,
    );

    // A refresh builds a new fake that reads the same host store.
    final second = FakeStoreCartRepository(
      seeded: false,
      readCartJson: store.read,
      writeCartJson: store.write,
    );
    final view = await second.view('preview-customer', ShippingMethod.delivery);

    expect(view.entries.single.productId, 'pp-sunscreen');
    expect(view.entries.single.name, 'واقي شمس ٥٠');
    expect(view.entries.single.unitPrice, 120);
    expect(view.entries.single.quantity, 2);
  });

  test('a cart the customer emptied stays empty on the next visit', () async {
    final store = hostStore();
    final first = FakeStoreCartRepository(
      seeded: false,
      readCartJson: store.read,
      writeCartJson: store.write,
    );
    await first.add(
      'preview-customer',
      productId: 'sp-air-runner',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );
    await first.clear('preview-customer', ShippingMethod.delivery);

    final second = FakeStoreCartRepository(
      seeded: false,
      readCartJson: store.read,
      writeCartJson: store.write,
    );
    final view = await second.view('preview-customer', ShippingMethod.delivery);
    expect(view.entries, isEmpty);
  });

  test('with no host store the cart is the in-memory fake, as before', () async {
    final repo = FakeStoreCartRepository(seeded: false);
    await repo.add(
      'preview-customer',
      productId: 'sp-air-runner',
      quantity: 1,
      shipping: ShippingMethod.delivery,
    );
    final view = await repo.view('preview-customer', ShippingMethod.delivery);
    expect(view.entries, hasLength(1));
  });
}
