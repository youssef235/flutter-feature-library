// The store home's header carries the cart count. On a cold start nothing had
// read the cart yet, so the badge showed no number while the server cart still
// held a line: a refresh read as a lost cart.
import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/store/store_cart_part.dart';
import 'package:banna_app/connectors/store_part.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late FeatureContext ctx;
  late StoreCartFeature cart;

  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    cart = StoreCartFeature(repository: FakeStoreCartRepository(seeded: true));
    cart.init(ctx);
  });

  StoreWiring wiring() => StoreWiring(
    eventBus: bus,
    features: [cart],
    sessionUserId: () => 'u1',
  );

  test('the store home opening reads the cart, so the badge has a number', () async {
    expect(cart.cubit.state.cart, isNull);

    const StoreCartPart().ensureEntryLoaded(wiring());
    await Future<void>.delayed(const Duration(milliseconds: 120));

    expect(cart.cubit.state.status, StoreCartStatus.ready);
    expect(cart.cubit.state.userId, 'u1');
    expect(cart.cubit.state.cart?.itemCount, greaterThan(0));
  });

  test('no session user: the cart is not read for nobody', () async {
    final anonymous = StoreWiring(
      eventBus: bus,
      features: [cart],
      sessionUserId: () => null,
    );

    const StoreCartPart().ensureEntryLoaded(anonymous);
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(cart.cubit.state.cart, isNull);
  });
}
