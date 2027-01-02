import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// A repository throws a code and its own Arabic sentence, because the
/// backend answers in Arabic. An English app must draw its own words instead:
/// the owner sells these apps to Gulf merchants who never read Arabic.
void main() {
  late EventBus bus;
  late StoreCartCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: bus,
    );
  });

  tearDown(() {
    AppMoney.reset();
    cubit.close();
  });

  test('an English app reads its own words for a coupon the server '
      'does not honour', () async {
    AppMoney.apply(languageCode: 'en');
    await cubit.loadFor('u1');

    await cubit.applyCoupon('NOT-A-CODE');

    expect(cubit.state.couponError, StoreCartStrings.en.couponNotFound);
    expect(cubit.state.couponError, 'That code is not there');
  });

  test('an English app reads its own words for a product the server '
      'no longer has', () async {
    AppMoney.apply(languageCode: 'en');
    await cubit.loadFor('u1');

    final added = await cubit.addProduct(
      productId: 'no-such-product',
      quantity: 1,
    );

    expect(added, isFalse);
    expect(cubit.state.errorMessage, StoreCartStrings.en.notFound);
    expect(cubit.state.errorMessage, 'That item is not there');
  });

  test('an English app reads its own words for a line it no longer has',
      () async {
    AppMoney.apply(languageCode: 'en');
    await cubit.loadFor('u1');

    // remove() is idempotent on purpose (a line already gone is the state the
    // customer asked for), so the line the server no longer has is the one a
    // quantity change names.
    await cubit.changeQuantity('no-such-line', 2);

    expect(cubit.state.errorMessage, StoreCartStrings.en.notFound);
  });

  test('an Arabic app keeps the repository sentence letter for letter',
      () async {
    // The fake throws a different sentence for the same code, which is why
    // the Arabic path must not go through the strings class by code: the
    // words an owner already ships cannot change.
    await cubit.loadFor('u1');

    await cubit.applyCoupon('NOT-A-CODE');

    expect(cubit.state.couponError, 'هذا الكود غير موجود');
  });
}
