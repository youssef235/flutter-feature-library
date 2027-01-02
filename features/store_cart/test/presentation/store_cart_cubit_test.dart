import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  retryTests();
  late FakeStoreCartRepository repository;
  late EventBus bus;
  late StoreCartCubit cubit;

  setUp(() {
    repository = FakeStoreCartRepository();
    bus = EventBus();
    cubit = StoreCartCubit(repository: repository, eventBus: bus);
  });

  tearDown(() => cubit.close());

  test('loads the design cart with its summary', () async {
    await cubit.loadFor('u1');
    final cart = cubit.state.cart!;
    expect(cart.entries, hasLength(3));
    expect(cart.itemCount, 4);
    expect(cart.subtotal, 5098);
    expect(cart.seasonDiscount, 1001);
    // No city picked yet: the server cannot price the delivery, so it says so
    // instead of charging a number nobody chose.
    expect(cart.needsCity, isTrue);
    expect(cart.shippingCost, 0);
    expect(cart.total, 4097);
    expect(cart.remainingForFreeShipping, 903);
  });

  test('picking a city prices the delivery from the server', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.cities, hasLength(2));
    await cubit.selectCity(
      const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
    );
    final cart = cubit.state.cart!;
    expect(cart.needsCity, isFalse);
    expect(cart.shippingCity!.name, 'الجيزة');
    expect(cart.shippingCost, 30);
    expect(cart.total, 4127);
  });

  test('a store with no delivery city collects from the branch', () async {
    final noCity = StoreCartCubit(
      repository: FakeStoreCartRepository(cities: const []),
      eventBus: bus,
    );
    addTearDown(noCity.close);
    await noCity.loadFor('u1');

    expect(noCity.state.cities, isEmpty);
    // No city to pick is not a dead end: the order is a pickup, the
    // shipping costs nothing, and the total is final.
    expect(noCity.state.cart!.shippingMethod, ShippingMethod.pickup);
    expect(noCity.state.cart!.needsCity, isFalse);
    expect(noCity.state.cart!.shippingCost, 0);
  });

  test('an add before the first load adopts the host user', () async {
    final early = StoreCartCubit(
      repository: repository,
      eventBus: bus,
      userIdProvider: () => 'u1',
    );
    addTearDown(early.close);
    await early.addProduct(productId: 'sp-air-runner', quantity: 1);
    expect(early.state.userId, 'u1');
    expect(
      early.state.cart!.entries.map((e) => e.productId),
      contains('sp-air-runner'),
    );
  });

  test('the stepper re-prices and zero removes the line', () async {
    await cubit.loadFor('u1');
    await cubit.changeQuantity('sce-2', 3);
    expect(cubit.state.cart!.itemCount, 5);
    await cubit.changeQuantity('sce-2', 0);
    expect(cubit.state.cart!.entries, hasLength(2));
  });

  test(
    'selectShipping switches to pickup and drops the delivery price',
    () async {
      await cubit.loadFor('u1');
      await cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
      );
      expect(cubit.state.cart!.shippingCost, 30);
      expect(cubit.state.cart!.needsCity, isFalse);
      await cubit.selectShipping(ShippingMethod.pickup);
      expect(cubit.state.cart!.shippingCost, 0);
      expect(cubit.state.cart!.total, 4097);
    },
  );

  test('clear empties the cart', () async {
    await cubit.loadFor('u1');
    await cubit.clear();
    expect(cubit.state.cart!.entries, isEmpty);
  });

  test('addProduct resolves the price server-side', () async {
    await cubit.loadFor('u1');
    await cubit.clear();
    await cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 2,
      sizeLabel: '٤٢',
    );
    final cart = cubit.state.cart!;
    expect(cart.entries.single.unitPrice, 1499);
    expect(cart.subtotal, 2998);
  });

  test('adding the same product twice is one line whose quantity grows, not '
      'two rows of one', () async {
    await cubit.loadFor('u1');
    await cubit.clear();
    await cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 1,
      sizeLabel: '٤٢',
      colorLabel: 'أبيض',
    );
    await cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 1,
      sizeLabel: '٤٢',
      colorLabel: 'أبيض',
    );

    final cart = cubit.state.cart!;
    expect(cart.entries, hasLength(1));
    expect(cart.entries.single.quantity, 2);
    expect(cart.itemCount, 2);
  });

  test('two taps landing together still make one line of two, not two rows '
      'of one', () async {
    await cubit.loadFor('u1');
    await cubit.clear();

    // Both taps are in flight before either one has updated the cart.
    final a = cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 1,
      sizeLabel: '٤٢',
      colorLabel: 'أبيض',
    );
    final b = cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 1,
      sizeLabel: '٤٢',
      colorLabel: 'أبيض',
    );
    await Future.wait([a, b]);

    final cart = cubit.state.cart!;
    expect(cart.entries, hasLength(1));
    expect(cart.entries.single.quantity, 2);
    expect(cart.itemCount, 2);
  });

  test('a different size or colour stays its own line', () async {
    await cubit.loadFor('u1');
    await cubit.clear();
    await cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 1,
      sizeLabel: '٤٢',
    );
    await cubit.addProduct(
      productId: 'sp-air-runner',
      quantity: 1,
      sizeLabel: '٤٣',
    );

    expect(cubit.state.cart!.entries, hasLength(2));
  });

  test(
    'confirmOrder places the order, emits the bus event and clears',
    () async {
      await cubit.loadFor('u1');
      cubit.selectAddress('١٢ شارع التحرير، القاهرة');
      final placed = expectLater(
        bus.on<StoreOrderPlaced>(),
        emits(isA<StoreOrderPlaced>()),
      );
      await cubit.selectShipping(ShippingMethod.pickup);
      await cubit.confirmOrder();
      await placed;
      expect(cubit.state.lastOrder!.orderNumber, startsWith('SO-'));
      expect(cubit.state.lastOrder!.total, 4097);
      expect(cubit.state.cart!.entries, isEmpty);
    },
  );

  test(
    'a typed address is saved with the city and becomes the order one',
    () async {
      await cubit.loadFor('u1');
      await cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
      );
      await cubit.saveAddress('١٢ شارع الهرم');
      expect(cubit.state.addressLabel, '١٢ شارع الهرم');
      expect(cubit.state.addresses.single.cityId, 'cty-giza');
      expect(cubit.state.addresses.single.cityName, 'الجيزة');
    },
  );

  test(
    'an app without saved addresses still takes the typed address',
    () async {
      repository.failAddressSave = true;
      await cubit.loadFor('u1');
      await cubit.saveAddress('١٢ شارع الهرم');
      expect(cubit.state.addressLabel, '١٢ شارع الهرم');
      expect(cubit.state.addresses, isEmpty);
      expect(cubit.state.errorMessage, contains('قائمة العناوين'));
    },
  );

  test('picking a saved address brings its city with it', () async {
    await cubit.loadFor('u1');
    await cubit.selectCity(
      const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
    );
    await cubit.saveAddress('٥ شارع التحرير');
    await cubit.selectCity(null);
    expect(cubit.state.cart!.needsCity, isTrue);
    final saved = cubit.state.addresses.single;
    await cubit.selectSavedAddress(saved);
    expect(cubit.state.addressLabel, '٥ شارع التحرير');
    expect(cubit.state.selectedCity!.name, 'الجيزة');
    expect(cubit.state.cart!.shippingCost, 30);
  });

  test('a typed address keeps the number the courier calls', () async {
    // A delivery with no number is one the pharmacy cannot make: the number
    // typed in the address dialog rides the address to the server.
    final repo = FakeStoreCartRepository();
    final c = StoreCartCubit(repository: repo, eventBus: EventBus());
    await c.loadFor('u1');
    await c.saveAddress('٥ شارع التحرير', phone: '01012345678');
    expect(c.state.addresses.last.phone, '01012345678');
  });

  test(
    'a saved address is the order one without the customer picking it',
    () async {
      // The account already holds an address: the checkout must show it and
      // its city instead of «مفيش عنوان لسه», or the customer cannot buy.
      final repo = FakeStoreCartRepository();
      await repo.saveAddress(
        'u1',
        details: '٥ شارع التحرير',
        phone: '01012345678',
        cityId: 'cty-giza',
      );
      final c = StoreCartCubit(repository: repo, eventBus: EventBus());
      await c.loadFor('u1');
      expect(c.state.addressLabel, '٥ شارع التحرير');
      expect(c.state.selectedCity?.name, 'الجيزة');
    },
  );

  test(
    'a confirm tap without a user says why instead of doing nothing',
    () async {
      // The store app has not restored a session: the tap must still answer.
      await cubit.confirmOrder();
      expect(cubit.state.checkingOut, isFalse);
      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.errorMessage, isNot(''));
    },
  );

  test(
    'a failure that is not a cart error never leaves the button stuck',
    () async {
      final repo = _ThrowingRepository();
      final c = StoreCartCubit(repository: repo, eventBus: EventBus());
      await c.loadFor('u1');
      await c.confirmOrder();
      expect(c.state.checkingOut, isFalse);
      expect(c.state.errorMessage, isNotNull);
    },
  );

  test('confirmOrder on an empty cart surfaces a friendly error', () async {
    await cubit.loadFor('u1');
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await cubit.clear();
    await cubit.selectCity(
      const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
    );
    await cubit.confirmOrder();
    expect(cubit.state.lastOrder, isNull);
    expect(cubit.state.errorMessage, 'السلة فاضية');
  });
  test('picking the missing city clears the line that asked for it', () async {
    // The reason under the button must disappear the moment the requirement
    // is met, otherwise the customer reads a complaint about what they just
    // did (seen live on the store checkout).
    await cubit.loadFor('u1');
    cubit.selectAddress('١٢ شارع ٩، المعادي، القاهرة');
    cubit.startCheckout();
    expect(cubit.state.errorMessage, 'اختار مدينة التوصيل الأول.');
    await cubit.selectCity(
      const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 45),
    );
    expect(cubit.state.errorMessage, isNull);
  });

  test('a confirm tap with no shipping address says why', () async {
    await cubit.loadFor('u1');
    await cubit.selectCity(
      const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
    );
    await cubit.confirmOrder();
    expect(cubit.state.lastOrder, isNull);
    expect(cubit.state.errorMessage, contains('عنوان الشحن'));
  });
  test(
    'an online-payment order is registered but never announced early',
    () async {
      // A card order exists only so the payment intent has an amount to read:
      // the customer must never see a confirmation before the gateway answers.
      // Seen live: choosing «بطاقة» and paying produced «طلبك اتأكد» with no
      // payment at all.
      await cubit.loadFor('u1');
      cubit.selectAddress('١٢ شارع ٩، المعادي، القاهرة');
      await cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 45),
      );
      final placed = <String>[];
      final sub = bus.on<StoreOrderPlaced>().listen(
        (e) => placed.add(e.orderNumber),
      );
      await cubit.confirmOrder(announce: false);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.lastOrder, isNotNull);
      expect(placed, isEmpty);
      // The gateway read PAID: the same order is announced, and only then.
      cubit.announceLastOrder();
      await Future<void>.delayed(Duration.zero);
      expect(placed, [cubit.state.lastOrder!.orderNumber]);
      await sub.cancel();
    },
  );

  test('a cash order is still announced by confirmOrder itself', () async {
    await cubit.loadFor('u1');
    cubit.selectAddress('١٢ شارع ٩، المعادي، القاهرة');
    await cubit.selectCity(
      const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 45),
    );
    final placed = <String>[];
    final sub = bus.on<StoreOrderPlaced>().listen(
      (e) => placed.add(e.orderNumber),
    );
    await cubit.confirmOrder();
    await Future<void>.delayed(Duration.zero);
    expect(placed, hasLength(1));
    await sub.cancel();
  });


  test('applying an empty code says what is missing', () async {
    await cubit.loadFor('u1');
    await cubit.applyCoupon('   ');
    // Measured live: the button did nothing at all with an empty field.
    expect(cubit.state.couponError, 'اكتب كود الخصم الأول');
  });

}

final class _ThrowingRepository implements StoreCartRepository {
  final _inner = FakeStoreCartRepository();

  @override
  Future<StoreCartView> view(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) => _inner.view(userId, shipping, cityId: cityId);

  @override
  Future<StoreCheckoutResult> checkout(
    String userId, {
    String? addressLabel,
    ShippingMethod? shipping,
    String? paymentLabel,
    String? cityId,
  }) async => throw StateError('bad body');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FlakyRepository implements StoreCartRepository {
  final _inner = FakeStoreCartRepository();
  bool failing = true;

  @override
  Future<StoreCartView> view(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) {
    if (failing) throw const StoreCartException('server', 'تعذّر الاتصال');
    return _inner.view(userId, shipping, cityId: cityId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void retryTests() {
  test('retry re-runs the failed load and recovers', () async {
    final repo = _FlakyRepository();
    final cubit = StoreCartCubit(repository: repo, eventBus: EventBus());
    addTearDown(cubit.close);
    await cubit.loadFor('u1');
    expect(cubit.state.status, StoreCartStatus.failure);
    repo.failing = false;
    await cubit.retry();
    expect(cubit.state.status, StoreCartStatus.ready);
    expect(cubit.state.cart!.entries, isNotEmpty);
  });
}
