/// Composition integration harness - the library's #1 quality gate.
///
/// Standing rule 5 (composability contract): "Composition is tested, not
/// assumed." Youssef's overnight directive (26 Nov 2026) makes these tests
/// the first priority of the implementation phase: they prove that feature
/// modules mount together in one host app, that their route tables and ids
/// never collide, that cross-feature communication flows through the shared
/// EventBus, and that every feature's `module.yaml` manifest stays
/// resolvable by the future composition engine.
///
/// Adding a feature to the harness is one line in [_mountedFeatures] - the
/// same line the host app adds to its feature list.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:feature_support/feature_support.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// One feature mounted by the host app, paired with its manifest location.
///
/// [manifestPath] and [packageRoot] are relative to `app/`, the working
/// directory of `flutter test` runs for this package.
final class MountedFeature {
  const MountedFeature({
    required this.create,
    required this.manifestPath,
    required this.packageRoot,
  });

  final FeatureModule Function() create;
  final String manifestPath;
  final String packageRoot;
}

/// The composition under test. Every feature the host app ships with,
/// exactly as `app/lib/main.dart` mounts them.
const List<MountedFeature> _mountedFeatures = [
  MountedFeature(
    create: AuthFeature.new,
    manifestPath: '../features/auth/module.yaml',
    packageRoot: '../features/auth',
  ),
  MountedFeature(
    create: ProfileFeature.new,
    manifestPath: '../features/profile/module.yaml',
    packageRoot: '../features/profile',
  ),
  MountedFeature(
    create: NotificationsFeature.new,
    manifestPath: '../features/notifications/module.yaml',
    packageRoot: '../features/notifications',
  ),
  MountedFeature(
    create: CartFeature.new,
    manifestPath: '../features/cart/module.yaml',
    packageRoot: '../features/cart',
  ),
  MountedFeature(
    create: OrdersFeature.new,
    manifestPath: '../features/orders/module.yaml',
    packageRoot: '../features/orders',
  ),
  MountedFeature(
    create: FavoritesFeature.new,
    manifestPath: '../features/favorites/module.yaml',
    packageRoot: '../features/favorites',
  ),
  MountedFeature(
    create: RatingFeature.new,
    manifestPath: '../features/rating/module.yaml',
    packageRoot: '../features/rating',
  ),
  MountedFeature(
    create: AddressesFeature.new,
    manifestPath: '../features/addresses/module.yaml',
    packageRoot: '../features/addresses',
  ),
  MountedFeature(
    create: CouponsFeature.new,
    manifestPath: '../features/coupons/module.yaml',
    packageRoot: '../features/coupons',
  ),
  MountedFeature(
    create: LoyaltyFeature.new,
    manifestPath: '../features/loyalty/module.yaml',
    packageRoot: '../features/loyalty',
  ),
  MountedFeature(
    create: SupportFeature.new,
    manifestPath: '../features/support/module.yaml',
    packageRoot: '../features/support',
  ),
  MountedFeature(
    create: StoreCatalogFeature.new,
    manifestPath: '../features/store_catalog/module.yaml',
    packageRoot: '../features/store_catalog',
  ),
  MountedFeature(
    create: StoreCartFeature.new,
    manifestPath: '../features/store_cart/module.yaml',
    packageRoot: '../features/store_cart',
  ),
  MountedFeature(
    create: StorePaymentFeature.new,
    manifestPath: '../features/store_payment/module.yaml',
    packageRoot: '../features/store_payment',
  ),
  MountedFeature(
    create: StoreOrdersFeature.new,
    manifestPath: '../features/store_orders/module.yaml',
    packageRoot: '../features/store_orders',
  ),
  MountedFeature(
    create: StoreFavoritesFeature.new,
    manifestPath: '../features/store_favorites/module.yaml',
    packageRoot: '../features/store_favorites',
  ),
  MountedFeature(
    create: StoreCouponsFeature.new,
    manifestPath: '../features/store_coupons/module.yaml',
    packageRoot: '../features/store_coupons',
  ),
  MountedFeature(
    create: StoreSupportFeature.new,
    manifestPath: '../features/store_support/module.yaml',
    packageRoot: '../features/store_support',
  ),
  MountedFeature(
    create: BookingCatalogFeature.new,
    manifestPath: '../features/booking_catalog/module.yaml',
    packageRoot: '../features/booking_catalog',
  ),
  MountedFeature(
    create: BookingFlowFeature.new,
    manifestPath: '../features/booking_flow/module.yaml',
    packageRoot: '../features/booking_flow',
  ),
  MountedFeature(
    create: MyBookingsFeature.new,
    manifestPath: '../features/my_bookings/module.yaml',
    packageRoot: '../features/my_bookings',
  ),
  MountedFeature(
    create: BookingRemindersFeature.new,
    manifestPath: '../features/booking_reminders/module.yaml',
    packageRoot: '../features/booking_reminders',
  ),
  MountedFeature(
    create: BookingRatingFeature.new,
    manifestPath: '../features/booking_rating/module.yaml',
    packageRoot: '../features/booking_rating',
  ),
  MountedFeature(
    create: BookingSearchFeature.new,
    manifestPath: '../features/booking_search/module.yaml',
    packageRoot: '../features/booking_search',
  ),
  MountedFeature(
    create: BookingBranchesFeature.new,
    manifestPath: '../features/booking_branches/module.yaml',
    packageRoot: '../features/booking_branches',
  ),
  MountedFeature(
    create: BookingChatFeature.new,
    manifestPath: '../features/booking_chat/module.yaml',
    packageRoot: '../features/booking_chat',
  ),
  MountedFeature(
    create: CatalogFeature.new,
    manifestPath: '../features/catalog/module.yaml',
    packageRoot: '../features/catalog',
  ),
  MountedFeature(
    create: SettingsFeature.new,
    manifestPath: '../features/settings/module.yaml',
    packageRoot: '../features/settings',
  ),
];

/// Builds a fresh host context per test: no shared state can leak between
/// mounts, exactly like a cold app start.
FeatureContext _freshContext(EventBus eventBus) =>
    FeatureContext(eventBus: eventBus, storage: InMemoryKeyValueStore());

void main() {
  group('mount contract', () {
    for (final entry in _mountedFeatures) {
      test('${entry.create().title} inits against a fresh FeatureContext', () {
        final feature = entry.create();
        feature.init(_freshContext(EventBus()));

        expect(feature.id, isNotEmpty);
        expect(feature.title, isNotEmpty);
      });

      test('${entry.create().title} declares a valid route table', () {
        final feature = entry.create()..init(_freshContext(EventBus()));

        expect(
          feature.routes,
          isNotEmpty,
          reason: 'a mounted feature must contribute at least one route',
        );
        expect(
          feature.routes.keys,
          contains(feature.initialRoute),
          reason: 'initialRoute must be one of the declared routes',
        );
        for (final path in feature.routes.keys) {
          expect(
            path,
            startsWith('/'),
            reason: 'route paths must be absolute, got "$path"',
          );
        }
      });
    }
  });

  group('cross-feature composition', () {
    test('feature ids are unique across the mounted set', () {
      final ids = _mountedFeatures.map((entry) => entry.create().id).toList();
      expect(
        ids.toSet(),
        hasLength(ids.length),
        reason: 'duplicate feature id in the mounted set: $ids',
      );
    });

    test('route paths never collide across features', () {
      final seen = <String, String>{};
      for (final entry in _mountedFeatures) {
        final feature = entry.create()..init(_freshContext(EventBus()));
        for (final path in feature.routes.keys) {
          final owner = seen[path];
          expect(
            owner,
            isNull,
            reason:
                'route "$path" is contributed by both '
                '"$owner" and "${feature.id}"',
          );
          seen[path] = feature.id;
        }
      }
    });

    test('the combined route table the host receives is well-formed', () {
      // Mirrors how BannaApp merges feature routes into MaterialApp.
      final combined = <String, WidgetBuilder?>{};
      for (final entry in _mountedFeatures) {
        final feature = entry.create()..init(_freshContext(EventBus()));
        combined.addAll(
          feature.routes.map((path, builder) => MapEntry(path, builder)),
        );
      }
      expect(combined.values, everyElement(isNotNull));
    });
  });

  group('event channel', () {
    test('auth events reach host subscribers on the shared EventBus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final auth = AuthFeature()..init(_freshContext(eventBus));

      // The host subscribes before any feature emits - this is the exact
      // channel the host app uses to swap screens after login.
      final signedIn = expectLater(
        eventBus.on<UserSignedIn>(),
        emits(isA<UserSignedIn>()),
      );

      await auth.cubit.register('Test User', 'test@example.com', 'secret123');
      await signedIn;
    });

    test(
      'failed auth surfaces as AuthFailed, never as a silent state',
      () async {
        final eventBus = EventBus();
        addTearDown(eventBus.dispose);
        final auth = AuthFeature()..init(_freshContext(eventBus));

        final failed = expectLater(
          eventBus.on<AuthFailed>(),
          emits(isA<AuthFailed>()),
        );

        // No account was registered, so this sign-in must fail loudly on the
        // bus - hosts and analytics features rely on that contract.
        await auth.cubit.signIn('ghost@example.com', 'secret123');
        await failed;
      },
    );

    test('checkout composes: the cart snapshot flows into orders and '
        'OrderPlaced comes back on the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final cart = CartFeature()..init(context);
      final orders = OrdersFeature()..init(context);

      await cart.loadFor('u1');
      await orders.loadFor('u1');
      await cart.onDishAdded(
        itemId: 'd1',
        itemName: 'طبق تجريبي',
        quantity: 2,
        unitPrice: 50,
      );

      // The exact host wiring from main.dart: the cart never imports the
      // orders feature, so the host snapshots cart state into the orders
      // incoming contract.
      orders.onDeliveryAddressChanged('المنزل — شارع التحرير');
      eventBus.on<CheckoutRequested>().listen((event) {
        final snapshot = cart.cubit.state.cart;
        orders.onCheckoutRequested(
          CheckoutCart(
            restaurantName: 'مطعم الشرق',
            lines: [
              for (final entry in snapshot.entries)
                OrderLine(
                  itemName: entry.itemName,
                  quantity: entry.quantity,
                  customization: entry.customizationSummary.isEmpty
                      ? null
                      : entry.customizationSummary,
                  unitPrice: entry.unitPrice,
                ),
            ],
            subtotal: snapshot.subtotal,
            discount: snapshot.discount,
            serviceFee: snapshot.serviceFee,
          ),
        );
      });

      final placed = expectLater(
        eventBus.on<OrderPlaced>(),
        emits(isA<OrderPlaced>()),
      );

      cart.cubit.checkout();
      // Microtask drain: the listener above is sync, so the draft is set.
      await Future<void>.value();
      final draft = orders.cubit.state.draft;
      expect(draft, isNotNull);
      expect(draft!.cart.lines, [
        const OrderLine(itemName: 'طبق تجريبي', quantity: 2, unitPrice: 50),
      ]);
      expect(draft.cart.subtotal, 100);

      // The default repository is seeded with the demo history, so the
      // placed order is one more row, not the only row.
      final beforeCount = orders.cubit.state.orders.length;
      await orders.cubit.confirm();
      await placed;
      expect(orders.cubit.state.orders, hasLength(beforeCount + 1));
    });

    test(
      'favorites composes: أضف للسلة lands in the cart through the host',
      () async {
        final eventBus = EventBus();
        addTearDown(eventBus.dispose);
        final context = _freshContext(eventBus);
        final cart = CartFeature()..init(context);
        final favorites = FavoritesFeature()..init(context);

        await cart.loadFor('u1');
        await favorites.loadFor('u1');

        // The exact host wiring from main.dart: favorites never imports
        // the cart, so the host maps its event onto addDish.
        eventBus.on<FavoriteAddToCartRequested>().listen((event) {
          cart.onDishAdded(
            itemId: event.itemId,
            itemName: event.itemName,
            quantity: 1,
            unitPrice: event.unitPrice,
          );
        });

        favorites.cubit.addToCart(FakeFavoritesRepository.designSeed.first);
        await Future<void>.delayed(Duration.zero);

        final entries = cart.cubit.state.cart.entries;
        expect(entries, hasLength(1));
        expect(entries.single.itemName, 'برجر كلاسيك');
        expect(entries.single.unitPrice, 85);
      },
    );

    test('rating composes: the host opens the form for a delivered order '
        'and OrderRated comes back on the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final rating = RatingFeature()..init(context);

      rating.loadFor('u1');

      // The exact host wiring from main.dart: the rating feature never
      // imports orders, so the host builds its RatingContext.
      final rated = expectLater(
        eventBus.on<OrderRated>(),
        emits(isA<OrderRated>()),
      );

      rating.startRating(
        const RatingContext(
          orderId: 1043,
          restaurantName: 'مطعم الشرق',
          orderNumberLabel: '#١٠٤٣',
          deliveredLabel: 'اتسلّم أمس ٨:٤٠ م',
          courierName: 'محمد سامي',
          deliveryMinutes: 27,
        ),
      );
      rating.cubit.setFoodRating(5);
      rating.cubit.setCourierRating(5);
      await rating.cubit.submit();

      await rated;
    });

    test('addresses composes: the first address becomes default and '
        'DefaultAddressChanged reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final addresses = AddressesFeature()..init(context);

      addresses.loadFor('u1');

      final changed = expectLater(
        eventBus.on<DefaultAddressChanged>(),
        emits(isA<DefaultAddressChanged>()),
      );

      await addresses.cubit.add('المنزل', '١٢ شارع التحرير');

      expect(addresses.cubit.state.addresses, hasLength(1));
      expect(addresses.cubit.state.defaultAddress?.label, 'المنزل');
      await changed;
    });

    test(
      'coupons composes: using a coupon emits CouponUsed on the bus',
      () async {
        final eventBus = EventBus();
        addTearDown(eventBus.dispose);
        final context = _freshContext(eventBus);
        final coupons = CouponsFeature()..init(context);

        coupons.loadFor('u1');

        final used = expectLater(
          eventBus.on<CouponUsed>(),
          emits(isA<CouponUsed>()),
        );

        expect(await coupons.cubit.use('SHARQ25'), isTrue);
        expect(coupons.cubit.state.active, hasLength(2));
        await used;
      },
    );

    test('loyalty composes: redeeming a reward emits '
        'LoyaltyRewardRedeemed on the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final loyalty = LoyaltyFeature()..init(context);

      loyalty.loadFor('u1');

      final redeemed = expectLater(
        eventBus.on<LoyaltyRewardRedeemed>(),
        emits(isA<LoyaltyRewardRedeemed>()),
      );

      expect(await loyalty.cubit.redeem('DISCOUNT25'), isTrue);
      expect(loyalty.cubit.state.account!.points, 220);
      await redeemed;
    });

    test('support composes: sending a message emits SupportMessageSent '
        'on the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final support = SupportFeature()..init(context);

      await support.cubit.loadFor('u1');

      final sent = expectLater(
        eventBus.on<SupportMessageSent>(),
        emits(isA<SupportMessageSent>()),
      );

      expect(await support.cubit.send('وين طلبي؟'), isTrue);
      expect(support.cubit.state.messages.last.sender, SupportSender.agent);
      await sent;
    });

    test('store catalog composes: add-to-cart emits '
        'StoreProductAddedToCart on the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final storeCatalog = StoreCatalogFeature()..init(context);

      await storeCatalog.cubit.load();
      await storeCatalog.cubit.openProduct('sp-air-runner');

      final added = expectLater(
        eventBus.on<StoreProductAddedToCart>(),
        emits(isA<StoreProductAddedToCart>()),
      );

      storeCatalog.cubit.addToCart(
        sizeLabel: '٤٢',
        colorLabel: 'بنفسجي ليلي',
        quantity: 1,
      );
      await added;
    });

    test('store cart composes: the host forwards add-to-cart and '
        'checkout emits StoreOrderPlaced', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final storeCatalog = StoreCatalogFeature()..init(context);
      final storeCart = StoreCartFeature()..init(context);

      // The exact wiring main.dart installs (rule 11): the catalog emits,
      // the host forwards to the cart's incoming contract.
      final sub = eventBus.on<StoreProductAddedToCart>().listen((event) {
        storeCart.cubit.addProduct(
          productId: event.productId,
          quantity: event.quantity,
          sizeLabel: event.sizeLabel,
          colorLabel: event.colorLabel,
        );
      });
      addTearDown(sub.cancel);

      await storeCart.cubit.loadFor('u1');
      await storeCart.cubit.clear();
      await storeCatalog.cubit.load();
      await storeCatalog.cubit.openProduct('sp-air-runner');
      storeCatalog.cubit.addToCart(
        sizeLabel: '٤٢',
        colorLabel: 'بنفسجي ليلي',
        quantity: 2,
      );
      // Let the forwarded call settle, then the cart holds the catalog's
      // product with the server-resolved price.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final cart = storeCart.cubit.state.cart!;
      expect(cart.entries.single.productId, 'sp-air-runner');
      expect(cart.entries.single.unitPrice, 1499);
      expect(cart.subtotal, 2998);

      final placed = expectLater(
        eventBus.on<StoreOrderPlaced>(),
        emits(isA<StoreOrderPlaced>()),
      );
      await storeCart.cubit.selectShipping(ShippingMethod.pickup);
      storeCart.cubit.selectAddress('١٢ شارع التحرير، القاهرة');
      await storeCart.cubit.confirmOrder();
      await placed;
      expect(storeCart.cubit.state.lastOrder!.orderNumber, startsWith('SO-'));
      expect(storeCart.cubit.state.cart!.entries, isEmpty);
    });

    test('store orders composes: the host reloads the list when a store '
        'order is placed', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final repo = _CountingStoreOrdersRepository();
      final storeOrders = StoreOrdersFeature(repository: repo)..init(context);
      final storeCart = StoreCartFeature()..init(context);

      // The exact wiring main.dart installs: the cart emits, the host
      // reloads the orders list.
      final sub = eventBus.on<StoreOrderPlaced>().listen((_) {
        storeOrders.loadFor('u1');
      });
      addTearDown(sub.cancel);

      storeOrders.loadFor('u1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final before = repo.calls;

      await storeCart.cubit.loadFor('u1');
      await storeCart.cubit.clear();
      await storeCart.cubit.addProduct(
        productId: 'sp-air-runner',
        quantity: 1,
        sizeLabel: '٤٢',
        colorLabel: 'بنفسجي ليلي',
      );
      await storeCart.cubit.selectShipping(ShippingMethod.pickup);
      storeCart.cubit.selectAddress('١٢ شارع التحرير، القاهرة');
      await storeCart.cubit.confirmOrder();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(repo.calls, greaterThan(before));
    });

    test('store payment composes: installments price the total, an online '
        'pay opens a checkout, cash on delivery confirms at once', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final context = _freshContext(eventBus);
      final fake = FakeStorePaymentRepository();
      final storePayment = StorePaymentFeature(repository: fake)..init(context);
      addTearDown(storePayment.cubit.close);

      // The order exists before the intent: the server takes the amount
      // from it, so the payment screen is given its number.
      await storePayment.cubit.loadFor(
        'u1',
        total: 4292,
        orderNumber: 'SO-1001',
      );
      // Installments still price the total, but they are not payable yet:
      // asking to pay with them opens no checkout and confirms nothing.
      await storePayment.cubit.select(StorePaymentChoice.installments);
      expect(storePayment.cubit.state.plans[0].monthlyAmount, 1463);
      await storePayment.cubit.pay();
      expect(storePayment.cubit.state.intent, isNull);
      expect(storePayment.cubit.state.completed, isFalse);

      // Online: the card is the one payable option. An intent is created and
      // the host is asked to open the gateway page; nothing is confirmed
      // before it reads PAID.
      final checkout = eventBus.on<PaymentCheckoutRequested>().first;
      await storePayment.cubit.select(StorePaymentChoice.savedCard);
      await storePayment.cubit.pay();
      final request = await checkout;
      expect(request.checkoutUrl, startsWith('http'));
      expect(storePayment.cubit.state.phase, PaymentIntentPhase.waiting);
      expect(storePayment.cubit.state.completed, isFalse);
      storePayment.cubit.stopPolling();

      // Cash on delivery needs no gateway and confirms straight away.
      await storePayment.cubit.select(StorePaymentChoice.cashOnDelivery);
      final completed = expectLater(
        eventBus.on<StorePaymentCompleted>(),
        emits(isA<StorePaymentCompleted>()),
      );
      await storePayment.cubit.pay();
      await completed;
      expect(storePayment.cubit.state.completed, isTrue);
    });
  });

  group('module.yaml conformance', () {
    const requiredKeys = [
      'id',
      'name',
      'version',
      'schemaVersion',
      'category',
      'dependencies',
      'compatible_with',
      'conflicts',
      'provides',
      'requires',
      'files',
      'configuration',
    ];

    for (final entry in _mountedFeatures) {
      final feature = entry.create()..init(_freshContext(EventBus()));

      late final YamlMap manifest;
      setUpAll(() {
        final file = File(entry.manifestPath);
        expect(
          file.existsSync(),
          isTrue,
          reason: 'every feature ships its module.yaml (README spec)',
        );
        manifest = loadYaml(file.readAsStringSync())['module'] as YamlMap;
      });

      test('${feature.id}: declares every required key', () {
        for (final key in requiredKeys) {
          expect(
            manifest.containsKey(key),
            isTrue,
            reason: 'module.yaml of "${feature.id}" is missing "$key"',
          );
        }
      });

      test('${feature.id}: manifest id matches the module code id', () {
        expect(
          manifest['id'],
          feature.id,
          reason: 'manifest id and FeatureModule.id must never drift',
        );
      });

      test('${feature.id}: version is semver', () {
        expect(
          manifest['version'].toString(),
          matches(RegExp(r'^\d+\.\d+\.\d+$')),
          reason:
              'the manifest is the source of truth for resolved '
              'builds, so versions must be strict semver',
        );
      });

      test('${feature.id}: dependencies resolve within the mounted set', () {
        final mountedIds = {
          'core',
          ..._mountedFeatures.map((entry) => entry.create().id),
        };
        final dependencies = (manifest['dependencies'] as YamlList).map(
          (d) => d.toString(),
        );
        for (final dependency in dependencies) {
          expect(
            mountedIds,
            contains(dependency),
            reason:
                '"${feature.id}" depends on "$dependency", which is '
                'not mounted - a missing dependency is a composition '
                'error caught here, not at build time',
          );
        }
      });

      test('${feature.id}: every required capability is provided', () {
        final provided = <String>{};
        for (final other in _mountedFeatures) {
          final otherManifest =
              loadYaml(File(other.manifestPath).readAsStringSync())['module']
                  as YamlMap;
          provided.addAll(
            (otherManifest['provides'] as YamlList).map((p) => p.toString()),
          );
        }
        final requires = (manifest['requires'] as YamlList).map(
          (r) => r.toString(),
        );
        for (final requirement in requires) {
          expect(
            provided,
            contains(requirement),
            reason:
                '"${feature.id}" requires "$requirement" but no '
                'mounted feature provides it',
          );
        }
      });

      test('${feature.id}: no conflict pair is mounted together', () {
        final conflicts = (manifest['conflicts'] as YamlList).map(
          (c) => c.toString(),
        );
        final mountedIds = _mountedFeatures
            .map((entry) => entry.create().id)
            .toSet();
        for (final conflict in conflicts) {
          expect(
            mountedIds,
            isNot(contains(conflict)),
            reason:
                '"${feature.id}" declares a conflict with '
                '"$conflict", yet both are mounted',
          );
        }
      });

      test('${feature.id}: configuration defaults are valid options', () {
        final configuration = manifest['configuration'] as YamlMap;
        expect(
          configuration,
          isNotEmpty,
          reason: 'rule 9: every feature exposes a typed config contract',
        );
        for (final entry_ in configuration.entries) {
          final option = entry_.value as YamlMap;
          final options = (option['options'] as YamlList)
              .map((o) => o.toString())
              .toList();
          expect(
            options,
            isNotEmpty,
            reason: 'config "${entry_.key}" must declare its options',
          );
          expect(
            options,
            contains(option['default']?.toString()),
            reason:
                'default of config "${entry_.key}" must be one of '
                'its declared options: $options',
          );
        }
      });

      test('${feature.id}: declared files exist on disk', () {
        final files = (manifest['files'] as YamlList).map((f) => f.toString());
        for (final path in files) {
          final resolved = Directory('${entry.packageRoot}/$path');
          expect(
            resolved.existsSync(),
            isTrue,
            reason:
                'manifest of "${feature.id}" mounts "$path", which '
                'does not exist under ${entry.packageRoot}',
          );
        }
      });
    }
  });

  group('store orders composition', () {
    test('the list loads through the mounted feature and opening a '
        'timeline reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final feature = StoreOrdersFeature()..init(_freshContext(eventBus));

      await feature.cubit.loadFor('u1');
      expect(
        feature.cubit.state.orders,
        hasLength(4),
        reason: 'the fake repository mirrors the designs s11 orders',
      );

      final viewed = expectLater(
        eventBus.on<StoreOrderTrackingViewed>(),
        emits(isA<StoreOrderTrackingViewed>()),
      );
      await feature.cubit.openTracking('u1', 'SO-2841');
      await viewed;
      expect(feature.cubit.state.detail?.steps, hasLength(5));
    });

    test('store favorites compose: the grid loads and a card tap '
        'reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final feature = StoreFavoritesFeature()..init(_freshContext(eventBus));

      await feature.cubit.loadFor('u1');
      expect(
        feature.cubit.state.favorites,
        hasLength(6),
        reason: 'the fake repository mirrors the design so1 grid',
      );

      final opened = expectLater(
        eventBus.on<StoreFavoriteProductOpened>(),
        emits(isA<StoreFavoriteProductOpened>()),
      );
      feature.cubit.openProduct('sp-air-runner');
      await opened;
    });

    test('store coupons compose: the wallet loads and using a coupon '
        'reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final feature = StoreCouponsFeature()..init(_freshContext(eventBus));

      await feature.cubit.loadFor('u1');
      expect(
        feature.cubit.state.available,
        hasLength(3),
        reason: 'the fake repository mirrors the design so2 wallet',
      );

      final used = expectLater(
        eventBus.on<StoreCouponUsed>(),
        emits(isA<StoreCouponUsed>()),
      );
      await feature.cubit.use('u1', 'FREESHIP');
      await used;
      expect(feature.cubit.state.history.first.code, 'FREESHIP');
    });

    test('store support composes: the chat loads and a sent message '
        'reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final feature = StoreSupportFeature()..init(_freshContext(eventBus));

      await feature.cubit.loadFor('u1');
      expect(
        feature.cubit.state.messages,
        hasLength(4),
        reason: 'the fake repository mirrors the design so3 transcript',
      );

      final sent = expectLater(
        eventBus.on<StoreSupportMessageSent>(),
        emits(isA<StoreSupportMessageSent>()),
      );
      final ok = await feature.cubit.send('تتبع طلبي');
      await sent;
      expect(ok, isTrue);
      expect(feature.cubit.state.messages, hasLength(6));
    });

    test('booking catalog composes: the home loads and a slot request '
        'reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final feature = BookingCatalogFeature()..init(_freshContext(eventBus));

      await feature.cubit.load();
      expect(
        feature.cubit.state.home!.featuredSpecialists,
        hasLength(3),
        reason: 'the fake repository mirrors the design b1 sections',
      );

      final opened = expectLater(
        eventBus.on<BookingServiceOpened>(),
        emits(isA<BookingServiceOpened>()),
      );
      await feature.cubit.openService('bsvc-haircut');
      await opened;

      final requested = expectLater(
        eventBus.on<BookingSlotSelectionRequested>(),
        emits(isA<BookingSlotSelectionRequested>()),
      );
      feature.cubit.requestSlotSelection();
      await requested;
    });

    test('booking flow composes: a catalog slot request starts the flow '
        'and a confirmation reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final catalog = BookingCatalogFeature()..init(_freshContext(eventBus));
      final flow = BookingFlowFeature()..init(_freshContext(eventBus));

      // Host wiring (rule 11): bus event -> flow entry point.
      final sub = eventBus.on<BookingSlotSelectionRequested>().listen((e) {
        flow.startFlow(
          serviceId: e.serviceId,
          packageName: e.packageName,
          specialistName: 'كريم عادل',
          venueName: 'صالون إليجانس',
          durationMin: 45,
          priceEgp: e.priceEgp,
        );
      });
      addTearDown(sub.cancel);

      await catalog.cubit.load();
      await catalog.cubit.openService('bsvc-haircut');
      final started = expectLater(
        eventBus.on<BookingFlowStarted>(),
        emits(isA<BookingFlowStarted>()),
      );
      catalog.cubit.requestSlotSelection();
      await started;
      expect(flow.cubit.state.selectedDateId, '2026-11-27');

      flow.cubit.selectSlot('٦:٠٠');
      // The confirmation asks for the customer's number and refuses without
      // one, because a booking the venue cannot call is not a booking. The
      // screen loads it from the profile as it opens; the host wiring here
      // does the same step.
      await flow.cubit.loadCustomerPhone('u1');
      final confirmed = expectLater(
        eventBus.on<BookingConfirmed>(),
        emits(isA<BookingConfirmed>()),
      );
      await flow.cubit.confirm('u1');
      await confirmed;
    });

    test('my bookings composes: the list loads, a confirmed booking '
        'reaches the bus and cancel moves a booking', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final mine = MyBookingsFeature()..init(_freshContext(eventBus));

      await mine.cubit.loadFor('guest-user');
      expect(
        mine.cubit.state.countOf(MyBookingsTab.upcoming),
        2,
        reason: 'the fake repository mirrors the design b7 cards',
      );

      final canceled = expectLater(
        eventBus.on<MyBookingCanceled>(),
        emits(isA<MyBookingCanceled>()),
      );
      await mine.cubit.cancel('guest-user', 'bk-1024');
      await canceled;
      expect(mine.cubit.state.countOf(MyBookingsTab.canceled), 2);
    });

    test('reminders and rating compose: the host feeds upcoming bookings '
        'and a review reaches the bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final mine = MyBookingsFeature()..init(_freshContext(eventBus));
      final reminders = BookingRemindersFeature()
        ..init(_freshContext(eventBus));
      final rating = BookingRatingFeature()..init(_freshContext(eventBus));
      eventBus.on<MyBookingsLoaded>().listen((e) {
        reminders.cubit.setUpcoming([
          for (final u in e.upcoming)
            UpcomingReminder(title: u.title, whenLabel: u.whenLabel),
        ]);
      });

      await mine.cubit.loadFor('guest-user');
      await Future<void>.delayed(Duration.zero);
      expect(reminders.cubit.state.upcoming, hasLength(2));

      await reminders.cubit.loadFor('guest-user');
      expect(reminders.cubit.state.view!.enabledCount, 3);

      rating.startReview(
        const ReviewTarget(bookingId: 'bk-0990', title: 't', subtitle: 's'),
      );
      final submitted = expectLater(
        eventBus.on<BookingReviewSubmitted>(),
        emits(isA<BookingReviewSubmitted>()),
      );
      // The form opens with no stars chosen; the customer picks them.
      rating.cubit.setStars(5);
      await rating.cubit.submit('guest-user');
      await submitted;
    });

    test('search, branches and chat compose on one bus', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final search = BookingSearchFeature()..init(_freshContext(eventBus));
      final branches = BookingBranchesFeature()..init(_freshContext(eventBus));
      final chat = BookingChatFeature()..init(_freshContext(eventBus));

      await search.searchFor('سبا');
      expect(search.cubit.state.venues, hasLength(5));
      final picked = expectLater(
        eventBus.on<BookingSearchVenueSelected>(),
        emits(isA<BookingSearchVenueSelected>()),
      );
      search.cubit.select(search.cubit.state.venues.first);
      await picked;

      await branches.cubit.load();
      final book = expectLater(
        eventBus.on<BookingBranchBookRequested>(),
        emits(isA<BookingBranchBookRequested>()),
      );
      branches.cubit.requestBooking();
      await book;

      await chat.cubit.loadFor('guest-user');
      await chat.cubit.send('guest-user', 'حجز مجموعة');
      expect(chat.cubit.state.thread!.messages, hasLength(4));
    });

    test('store reviews compose through the catalog feature without '
        'imports', () async {
      final eventBus = EventBus();
      addTearDown(eventBus.dispose);
      final feature = StoreCatalogFeature()..init(_freshContext(eventBus));

      await feature.reviewsCubit.loadFor('sp-air-runner');
      expect(
        feature.reviewsCubit.state.reviews,
        hasLength(3),
        reason: 'the fake repository mirrors the design s13 cards',
      );

      final requested = expectLater(
        eventBus.on<StoreReviewWriteRequested>(),
        emits(isA<StoreReviewWriteRequested>()),
      );
      feature.reviewsCubit.writeReview();
      await requested;
    });
  });
}

class _CountingStoreOrdersRepository implements StoreOrdersRepository {
  int calls = 0;

  @override
  Future<List<StoreOrder>> orders(String userId, String tab) async {
    calls++;
    return const [];
  }

  @override
  Future<StoreOrderDetail> order(String userId, String number) =>
      throw const StoreOrdersException('not_found', 'x');
}
