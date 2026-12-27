import 'package:app_core/app_core.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CartCubit', () {
    late CartCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      // The design's numbers assume a 15 ج delivery city; the price itself
      // comes from the app's cities, never from the code.
      cubit = CartCubit(
        repository: FakeCartRepository(),
        eventBus: eventBus,
        config: const CartConfig(deliveryFee: 15),
      );
      await cubit.loadFor('u-1');
    });

    test('loads an empty cart for a new user', () {
      expect(cubit.state.status, CartStatus.ready);
      expect(cubit.state.cart.isEmpty, isTrue);
    });

    test('addDish merges matching customizations', () async {
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        sizeLabel: 'وسط',
        quantity: 1,
        unitPrice: 95,
      );
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        sizeLabel: 'وسط',
        quantity: 2,
        unitPrice: 95,
      );
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        sizeLabel: 'كبير',
        quantity: 1,
        unitPrice: 110,
      );

      expect(cubit.state.cart.entries, hasLength(2));
      expect(cubit.state.cart.entries.first.quantity, 3);
    });

    test('totals follow the design example (r5)', () async {
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر كلاسيك',
        quantity: 2,
        unitPrice: 125,
      );
      await cubit.addDish(
        itemId: 'i2',
        itemName: 'شاورما عربي',
        quantity: 1,
        unitPrice: 70,
      );
      await cubit.addDish(
        itemId: 'i3',
        itemName: 'ميلك شيك لوتس',
        quantity: 1,
        unitPrice: 60,
      );
      await cubit.applyCoupon('SHARQ25');

      final cart = cubit.state.cart;
      expect(cart.subtotal, 380);
      expect(cart.discount, 95);
      expect(cart.deliveryFee, 15);
      // رسوم الخدمة come from the backend only: a cart the app priced
      // itself adds no fee, so the total is subtotal - discount + delivery.
      expect(cart.shownServiceFee, 0);
      expect(cart.total, 300);
    });

    test('delivery comes from the chosen city, not from the code', () async {
      final cityCubit = CartCubit(
        repository: FakeCartRepository(),
        eventBus: EventBus(),
        config: const CartConfig(deliveryFee: 45),
      );
      await cityCubit.loadFor('u-2');
      await cityCubit.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        quantity: 1,
        unitPrice: 100,
      );

      expect(cityCubit.state.cart.deliveryFee, 45);
      expect(cityCubit.state.cart.total, 145); // 100 + 45, no app-side fee
    });

    test(
      'unknown coupon lands in couponError without touching the cart',
      () async {
        await cubit.addDish(
          itemId: 'i1',
          itemName: 'برجر',
          quantity: 1,
          unitPrice: 85,
        );

        await cubit.applyCoupon('FAKE50');

        expect(cubit.state.couponError, 'كود الخصم هذا غير صحيح.');
        expect(cubit.state.cart.coupon, isNull);
      },
    );

    test('quantity edits and clear persist', () async {
      final repository = FakeCartRepository();
      final cubit2 = CartCubit(repository: repository, eventBus: EventBus());
      await cubit2.loadFor('u-9');
      await cubit2.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        quantity: 1,
        unitPrice: 85,
      );

      await cubit2.setQuantity(0, 4);
      expect(cubit2.state.cart.entries.single.quantity, 4);

      await cubit2.clearAll();
      expect(cubit2.state.cart.isEmpty, isTrue);
      final saved = await repository.cartOf('u-9');
      expect(saved.entries, isEmpty);
    });

    test('a fee the backend priced is shown and used verbatim', () async {
      // The screen never adds a fee of its own; when the response carries
      // one, its numbers win over anything the app could compute.
      final cubit = CartCubit(
        repository: _PricedCartRepository(
          totals: const CartTotals(
            subtotal: 100,
            discount: 0,
            deliveryFee: 10,
            serviceFee: 5,
            total: 115,
          ),
        ),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-priced');
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        quantity: 1,
        unitPrice: 100,
      );

      final cart = cubit.state.cart;
      expect(cart.subtotal, 100);
      expect(cart.shownServiceFee, 5);
      expect(cart.shownDeliveryFee, 10);
      expect(cart.total, 115);
    });

    test('checkout emits CheckoutRequested with the live total', () async {
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر',
        quantity: 1,
        unitPrice: 85,
      );
      final events = <CheckoutRequested>[];
      final sub = eventBus.on<CheckoutRequested>().listen(events.add);

      cubit.checkout();
      await Future<void>.delayed(Duration.zero);

      expect(events.single.total, 100);
      expect(events.single.entriesCount, 1);
      sub.cancel();
    });
  });
}

/// A repository whose cart arrives already priced by the backend.
final class _PricedCartRepository implements CartRepository {
  _PricedCartRepository({required this.totals});

  final CartTotals totals;
  final List<CartEntry> _entries = [];

  @override
  Future<({List<CartEntry> entries, Coupon? coupon, CartTotals totals})>
  cartOf(String userId) => Future.value((
    entries: List<CartEntry>.unmodifiable(_entries),
    coupon: null,
    totals: totals,
  ));

  @override
  Future<CartTotals> save(
    String userId,
    List<CartEntry> entries,
    Coupon? coupon,
  ) {
    _entries
      ..clear()
      ..addAll(entries);
    return Future.value(totals);
  }

  @override
  Future<Coupon> validateCoupon(String userId, String code) =>
      throw const CartException('coupon_unknown', 'x');

  @override
  Future<void> clear(String userId) {
    _entries.clear();
    return Future.value();
  }
}
