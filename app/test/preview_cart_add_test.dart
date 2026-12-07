import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

StoreCartCubit _cubit() => StoreCartCubit(
  repository: FakeStoreCartRepository(seeded: false),
  eventBus: EventBus(),
  loadPaymentMethods: () async => const [],
);

void main() {
  // The preview has no signed-in user. main.dart gives its cart the in-memory
  // fake and a preview id for exactly this reason: without a user id every
  // add returned before touching the cart and the card's add button did
  // nothing on screen.
  test('a preview cart adds under a preview id', () async {
    final cubit = _cubit();
    await cubit.loadFor('preview');
    expect(cubit.state.cart?.itemCount, 0, reason: 'a fresh preview is empty');
    await cubit.addProduct(productId: 'sp-cloud-walk', quantity: 1);
    expect(cubit.state.cart?.itemCount, 1,
        reason: 'the add button must change the cart, not return silently');
  });

  test('an add with no user at all changes nothing', () async {
    final cubit = _cubit();
    await cubit.addProduct(productId: 'sp-cloud-walk', quantity: 1);
    expect(cubit.state.cart?.itemCount ?? 0, 0);
  });
}
