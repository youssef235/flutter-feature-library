import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../lib/src/presentation/widgets/store_cart_format.dart';

/// The cart's numbers are the first thing a customer adds up in their head:
/// the subtotal must be exactly the sum of the rows, and the total must be
/// the subtotal minus the discount plus shipping, for any cart size.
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

  tearDown(() => bus.dispose());

  void expectTotalsMatchRows(StoreCartView cart) {
    final rows = cart.entries.fold<double>(0, (s, e) => s + e.lineTotal);
    for (final e in cart.entries) {
      expect(
        e.lineTotal,
        e.unitPrice * e.quantity,
        reason: '${e.name}: line total is unit price times quantity',
      );
    }
    expect(cart.subtotal, closeTo(rows, 0.001), reason: 'subtotal = rows');
    expect(
      cart.total,
      closeTo(cart.subtotal - cart.seasonDiscount + cart.shippingCost, 0.001),
      reason: 'total = subtotal - discount + shipping',
    );
    expect(
      cart.seasonDiscount,
      lessThanOrEqualTo(cart.subtotal),
      reason: 'a discount never exceeds what is in the cart',
    );
  }

  test('the seeded cart adds up', () async {
    await cubit.loadFor('u1');
    expectTotalsMatchRows(cubit.state.cart!);
  });

  test('a ten-line cart still adds up', () async {
    await cubit.loadFor('u1');
    for (final id in const [
      'sp-cloud-walk',
      'sp-night-vapor',
      'sp-trail-pro',
      'sp-flex-runner',
      'sp-pro-light-buds',
      'sp-air-runner',
      'sp-oversize-tee',
    ]) {
      await cubit.addProduct(productId: id, quantity: 1);
    }
    final cart = cubit.state.cart!;
    expectTotalsMatchRows(cart);
    // ignore: avoid_print
    print(
      'ROWS ${cart.entries.length} SUBTOTAL ${cart.subtotal} '
      'DISCOUNT ${cart.seasonDiscount} SHIPPING ${cart.shippingCost} '
      'TOTAL ${cart.total}',
    );
    for (final e in cart.entries) {
      // ignore: avoid_print
      print('${e.name} | ${e.unitPrice} x ${e.quantity} = ${e.lineTotal}');
    }
  });

  test('a large quantity keeps the sum honest', () async {
    await cubit.loadFor('u1');
    final first = cubit.state.cart!.entries.first;
    await cubit.changeQuantity(first.id, 7);
    expectTotalsMatchRows(cubit.state.cart!);
  });

  testWidgets('the pinned total is the cart total, whatever the cart size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await cubit.loadFor('u1');
      for (final id in const [
        'sp-cloud-walk',
        'sp-night-vapor',
        'sp-trail-pro',
        'sp-flex-runner',
        'sp-pro-light-buds',
        'sp-air-runner',
        'sp-oversize-tee',
      ]) {
        await cubit.addProduct(productId: id, quantity: 1);
      }
    });
    final cart = cubit.state.cart!;
    expectTotalsMatchRows(cart);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const StoreCartScreen()),
      ),
    );
    await tester.pump();
    final shown = cartFormatPrice(cart.total);
    expect(find.text(shown), findsWidgets, reason: 'pinned total shows $shown');
    expect(find.text('إتمام الشراء'), findsOneWidget);
  });

  test('a delivery cart with no city is not priced as free', () {
    // The server answers a delivery cart with no city with shippingCost 0 and
    // needsCity: true. That 0 means "not priced yet", so the screens must not
    // call it «مجاني» and must not show a final total.
    StoreCartView view({required double remaining}) => StoreCartView(
      entries: const [],
      subtotal: 70,
      seasonDiscount: 0,
      shippingMethod: ShippingMethod.delivery,
      shippingCost: 0,
      total: 70,
      freeShippingThreshold: 5000,
      remainingForFreeShipping: remaining,
      needsCity: true,
    );

    expect(view(remaining: 4930).shippingPriced, isFalse);
    // Over the threshold delivery really is free, city or no city: the figure
    // is the truth and the total stands.
    expect(view(remaining: 0).shippingPriced, isTrue);
  });
}
