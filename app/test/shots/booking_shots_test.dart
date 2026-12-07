import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:feature_catalog/feature_catalog.dart' as rc;
import 'package:feature_cart/feature_cart.dart' as rcart;
import 'package:feature_loyalty/feature_loyalty.dart' as rl;
import 'package:feature_support/feature_support.dart' as rs;
import 'package:feature_coupons/feature_coupons.dart' as rco;
import 'package:feature_rating/feature_rating.dart' as rr;
import 'package:feature_favorites/feature_favorites.dart' as rf;
import 'package:feature_orders/feature_orders.dart' as ro;
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';

/// Not a regression test: renders screens to /tmp/shots for visual review
/// against design/*.png. Run with `flutter test test/shots`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(() async {
    await loadShotFonts();
    if (Platform.environment['LIGHT'] == '1') MidnightThemeConfig.light = true;
  });

  testWidgets('b1 home', (tester) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
    await shoot(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider.value(
          value: cubit,
          child: const BookingHomeScreen(config: BookingCatalogConfig()),
        ),
      ),
      const Size(390, 844),
      '/tmp/shots/b1.png',
      before: cubit.load,
    );
    await bus.dispose();
  });

  Future<void> catalogShot(
    WidgetTester tester,
    Widget screen,
    String out,
    Future<void> Function(BookingCatalogCubit) prep,
  ) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
    await shoot(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider.value(value: cubit, child: screen),
      ),
      const Size(390, 844),
      out,
      before: () => prep(cubit),
    );
    await bus.dispose();
  }

  testWidgets('b2 service', (tester) async {
    await catalogShot(
      tester,
      const BookingServiceScreen(),
      '/tmp/shots/b2.png',
      (c) async {
        await c.load();
        await c.openService('bsvc-haircut');
        c.selectPackage(1);
      },
    );
  });

  testWidgets('b3 specialist', (tester) async {
    await catalogShot(
      tester,
      const BookingSpecialistScreen(),
      '/tmp/shots/b3.png',
      (c) async {
        await c.load();
        await c.openSpecialist('bsp-karem');
      },
    );
  });

  Future<void> flowShot(
    WidgetTester tester,
    Widget screen,
    String out,
    Future<void> Function(BookingFlowCubit) prep,
  ) async {
    final bus = EventBus();
    final cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: bus,
    );
    await shoot(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider.value(value: cubit, child: screen),
      ),
      const Size(390, 844),
      out,
      before: () async {
        await cubit.startFlow(
          serviceId: 'bsvc-haircut',
          packageName: 'حلاقة + ذقن',
          specialistName: 'كريم عادل',
          venueName: 'صالون إليجانس',
          durationMin: 45,
          priceEgp: 120,
        );
        await prep(cubit);
      },
    );
    await bus.dispose();
  }

  const flowCfg = BookingFlowConfig();
  testWidgets('b4 calendar', (tester) async {
    await flowShot(
      tester,
      const BookingCalendarScreen(config: flowCfg, userId: 'u1'),
      '/tmp/shots/b4.png',
      (c) async {},
    );
  });
  testWidgets('b5 slots', (tester) async {
    await flowShot(
      tester,
      const BookingSlotsScreen(config: flowCfg, userId: 'u1'),
      '/tmp/shots/b5.png',
      (c) async => c.selectSlot('٦:٠٠'),
    );
  });
  testWidgets('b6 confirm', (tester) async {
    await flowShot(
      tester,
      BookingConfirmScreen(config: flowCfg, userId: 'u1'),
      '/tmp/shots/b6.png',
      (c) async {
        c.selectSlot('٦:٠٠');
        c.confirmSlot();
      },
    );
  });

  Future<void> myShot(
    WidgetTester tester,
    Widget screen,
    String out,
    Future<void> Function(MyBookingsCubit) prep,
  ) async {
    final bus = EventBus();
    final cubit = MyBookingsCubit(
      repository: FakeMyBookingsRepository(),
      eventBus: bus,
    );
    await shoot(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider.value(value: cubit, child: screen),
      ),
      Size(390, 844),
      out,
      before: () => prep(cubit),
    );
    await bus.dispose();
  }

  testWidgets('b7 my bookings', (tester) async {
    await myShot(
      tester,
      MyBookingsScreen(config: MyBookingsConfig(), userId: 'u1'),
      '/tmp/shots/b7.png',
      (c) => c.loadFor('u1'),
    );
  });
  testWidgets('b8 detail', (tester) async {
    await myShot(
      tester,
      MyBookingDetailScreen(config: MyBookingsConfig(), userId: 'u1'),
      '/tmp/shots/b8.png',
      (c) => c.openDetail('u1', 'bk-1024'),
    );
  });

  Future<void> anyShot<C extends StateStreamableSource<Object?>>(
    WidgetTester tester,
    C cubit,
    Widget screen,
    String out,
    Future<void> Function() prep,
  ) async {
    await shoot(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider<C>.value(value: cubit, child: screen),
      ),
      const Size(390, 844),
      out,
      before: prep,
    );
  }

  testWidgets('b9-b11 bo1 bo2 b10', (tester) async {
    final bus = EventBus();
    final rem = BookingRemindersCubit(
      repository: FakeBookingRemindersRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      rem,
      const BookingRemindersScreen(
        config: BookingRemindersConfig(),
        userId: 'u1',
      ),
      '/tmp/shots/b9.png',
      () => rem.loadFor('u1'),
    );
    final rate =
        BookingRatingCubit(
          repository: FakeBookingRatingRepository(),
          eventBus: bus,
        )..startReview(
          const ReviewTarget(
            bookingId: 'bk-1',
            title: 'إيه رأيك في حلاقة النهاردة؟',
            subtitle: 'كريم عادل — صالون إليجانس — ٦:٠٠ م',
          ),
        );
    rate.setStars(5);
    rate.toggleTag('النضافة');
    rate.toggleTag('الدقة في الميعاد');
    rate.setTip(20);
    await anyShot(
      tester,
      rate,
      const BookingRatingScreen(config: BookingRatingConfig(), userId: 'u1'),
      '/tmp/shots/b10.png',
      () async {},
    );
    final search = BookingSearchCubit(
      repository: FakeBookingSearchRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      search,
      const BookingSearchScreen(config: BookingSearchConfig()),
      '/tmp/shots/b11.png',
      () => search.searchFor('سبا'),
    );
    final br = BookingBranchesCubit(
      repository: FakeBookingBranchesRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      br,
      const BookingBranchesScreen(config: BookingBranchesConfig()),
      '/tmp/shots/bo1.png',
      () => br.load(),
    );
    final chat = BookingChatCubit(
      repository: FakeBookingChatRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      chat,
      const BookingChatScreen(config: BookingChatConfig(), userId: 'u1'),
      '/tmp/shots/bo2.png',
      () => chat.loadFor('u1'),
    );
  });

  testWidgets('s1 store home', (tester) async {
    final bus = EventBus();
    final c = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreHomeScreen(config: StoreCatalogConfig()),
      '/tmp/shots/s1.png',
      () => c.load(),
    );
  });

  testWidgets('s2 s3 store', (tester) async {
    final bus = EventBus();
    final c = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreCategoriesScreen(),
      '/tmp/shots/s2.png',
      () => c.load(),
    );
    final c2 = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c2,
      const StoreListingScreen(),
      '/tmp/shots/s3.png',
      () async {
        await c2.load();
        await c2.openCategory(c2.state.home!.categories.first);
      },
    );
  });

  testWidgets('s4 s5 store', (tester) async {
    final bus = EventBus();
    final c = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreProductScreen(),
      '/tmp/shots/s4.png',
      () => c.openProduct('sp-air-runner'),
    );
    final c2 = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c2,
      const StoreSearchScreen(),
      '/tmp/shots/s5.png',
      () async {},
    );
  });

  testWidgets('s6 s7 cart', (tester) async {
    final bus = EventBus();
    final c = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreCartScreen(),
      '/tmp/shots/s6.png',
      () => c.loadFor('u1'),
    );
    final c2 = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c2,
      const StoreCheckoutScreen(),
      '/tmp/shots/s7.png',
      () => c2.loadFor('u1'),
    );
  });

  testWidgets('s9 payment', (tester) async {
    final bus = EventBus();
    final c = StorePaymentCubit(
      repository: FakeStorePaymentRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StorePaymentScreen(),
      '/tmp/shots/s9.png',
      () async {
        await c.loadFor('u1', total: 4292);
        c.select(StorePaymentChoice.installments);
      },
    );
  });

  testWidgets('s11 orders', (tester) async {
    final bus = EventBus();
    final c = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreOrdersScreen(userId: 'u1'),
      '/tmp/shots/s11.png',
      () => c.loadFor('u1'),
    );
  });

  testWidgets('s12 tracking', (tester) async {
    final bus = EventBus();
    final c = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreTrackingScreen(),
      '/tmp/shots/s12.png',
      () => c.openTracking('u1', 'SO-2841'),
    );
  });

  testWidgets('s10 confirmed', (tester) async {
    await shoot(
      tester,
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: StoreOrderConfirmedScreen(
          customerName: 'يوسف',
          orderNumber: 'SO-2841',
          itemCount: 4,
          total: 4292,
          etaLabel: 'السبت ٢٨ نوفمبر - الاثنين ٣٠',
          courier: 'أرامكس',
          onTrack: _noop,
          onContinueShopping: _noop,
        ),
      ),
      const Size(390, 844),
      '/tmp/shots/s10.png',
    );
  });

  testWidgets('s13 reviews', (tester) async {
    final bus = EventBus();
    final c = StoreReviewsCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreReviewsScreen(),
      '/tmp/shots/s13.png',
      () => c.loadFor('sp-air-runner'),
    );
  });

  testWidgets('so1 favorites', (tester) async {
    final bus = EventBus();
    final c = StoreFavoritesCubit(
      repository: FakeStoreFavoritesRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreFavoritesScreen(userId: 'u1'),
      '/tmp/shots/so1.png',
      () => c.loadFor('u1'),
    );
  });

  testWidgets('so2 coupons', (tester) async {
    final bus = EventBus();
    final c = StoreCouponsCubit(
      repository: FakeStoreCouponsRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreCouponsScreen(userId: 'u1'),
      '/tmp/shots/so2.png',
      () => c.loadFor('u1'),
    );
  });

  testWidgets('so3 support', (tester) async {
    final bus = EventBus();
    final c = StoreSupportCubit(
      repository: FakeStoreSupportRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      const StoreSupportScreen(config: StoreSupportConfig()),
      '/tmp/shots/so3.png',
      () => c.loadFor('u1'),
    );
  });

  for (final store in [true, false]) {
    testWidgets(store ? 's8 addresses' : 'ro1 addresses', (tester) async {
      final bus = EventBus();
      final repo = FakeAddressesRepository();
      final c = AddressesCubit(repository: repo, eventBus: bus);
      await anyShot(
        tester,
        c,
        AddressesScreen(
          config: const AddressesConfig(),
          tint: store ? MidnightTint.violet : MidnightTint.amber,
          title: store ? 'عناوين الشحن' : 'العناوين المحفوظة',
        ),
        store ? '/tmp/shots/s8.png' : '/tmp/shots/ro1.png',
        () async {
          await repo.add(
            'u1',
            'المنزل',
            '١٢ شارع التحرير، الدور ٣، شقة ٧ — المعادي، القاهرة',
            phone: '٠١١٢٢١١٨٧٧٩',
          );
          await repo.add(
            'u1',
            'الشغل',
            'برج النيل سيتي، الدور ١٢ — كورنيش النيل',
            note: store ? 'الاستقبال يستلم نيابة عني' : null,
          );
          await repo.add('u1', 'بيت العيلة', '٤٥ شارع جامعة الدول، المهندسين');
          await c.loadFor('u1');
        },
      );
    });
  }

  testWidgets('r2 menu', (tester) async {
    final bus = EventBus();
    final c = rc.CatalogCubit(
      repository: const rc.FakeCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      rc.MenuScreen(
        onItemTap: (_) {},
        onSearch: () {},
        cartBar: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: GradientButton(
            label: 'عرض السلة — ٣ أصناف (٢٤٥ ج)',
            onPressed: () {},
          ),
        ),
      ),
      '/tmp/shots/r2.png',
      () => c.load(rc.FakeCatalogRepository.sampleRestaurantId),
    );
  });

  testWidgets('r3 dish', (tester) async {
    final bus = EventBus();
    final c = rc.CatalogCubit(
      repository: const rc.FakeCatalogRepository(),
      eventBus: bus,
    );
    await anyShot(
      tester,
      c,
      rc.DishDetailScreen(onAdded: () {}),
      '/tmp/shots/r3.png',
      () async {
        await c.load(rc.FakeCatalogRepository.sampleRestaurantId);
        c.openItem('item-classic-burger');
        c.selectSize('size-m');
        c.toggleExtra('extra-cheese');
        c.toggleExtra('extra-bacon');
        c.setQuantity(2);
      },
    );
  });

  testWidgets('r5 cart', (tester) async {
    final c = rcart.CartCubit(
      repository: rcart.FakeCartRepository(),
      eventBus: EventBus(),
    );
    await anyShot(
      tester,
      c,
      rcart.CartScreen(onAddMore: () {}, onCheckout: () {}),
      '/tmp/shots/r5.png',
      () async {
        await c.loadFor('u1');
        await c.addDish(
          itemId: 'i1',
          itemName: 'برجر كلاسيك',
          sizeLabel: 'وسط',
          extraLabels: const ['جبنة زيادة'],
          quantity: 2,
          unitPrice: 125,
        );
        await c.addDish(
          itemId: 'i3',
          itemName: 'ميلك شيك لوتس',
          quantity: 1,
          unitPrice: 60,
        );
      },
    );
  });

  testWidgets('r6 r9 r10 r11 r12', (tester) async {
    ro.OrdersCubit mk() => ro.OrdersCubit(
      repository: ro.FakeOrdersRepository(),
      eventBus: EventBus(),
    );
    var c = mk();
    await anyShot(
      tester,
      c,
      const ro.CheckoutScreen(),
      '/tmp/shots/r6.png',
      () async {
        await c.loadFor('u1');
        c.beginCheckout(
          const ro.CheckoutCart(
            restaurantName: 'مطعم الشرق',
            lines: [ro.OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
            subtotal: 250,
            serviceFee: 5,
          ),
        );
      },
    );
    c = mk();
    await anyShot(
      tester,
      c,
      ro.OrderConfirmScreen(onBackHome: () {}, onTrack: () {}),
      '/tmp/shots/r9.png',
      () async {
        await c.loadFor('u1');
        c.beginCheckout(
          const ro.CheckoutCart(
            restaurantName: 'مطعم الشرق',
            lines: [ro.OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
            subtotal: 250,
            serviceFee: 5,
          ),
        );
        await c.confirm();
      },
    );
    c = mk();
    await anyShot(
      tester,
      c,
      const ro.OrderTrackingScreen(),
      '/tmp/shots/r10.png',
      () async {
        await c.loadFor('u1');
        c.selectOrder(_onTheWayOrder());
      },
    );
    c = mk();
    await anyShot(
      tester,
      c,
      ro.OrderDetailScreen(onTrack: () {}, onReorder: (_) {}, onHelp: (_) {}),
      '/tmp/shots/r11.png',
      () async {
        await c.loadFor('u1');
        c.selectOrder(_deliveredOrder());
      },
    );
    c = mk();
    await anyShot(
      tester,
      c,
      ro.OrdersScreen(
        onOpenOrder: (_) {},
        onTrack: (_) {},
        onReorder: (_) {},
        onRate: (_) {},
      ),
      '/tmp/shots/r12.png',
      () async {
        await c.loadFor('u1');
        c.beginCheckout(
          const ro.CheckoutCart(
            restaurantName: 'مطعم الشرق',
            lines: [ro.OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
            subtotal: 250,
            serviceFee: 5,
          ),
        );
        await c.confirm();
      },
    );
  });
  testWidgets('r13 r14', (tester) async {
    final rc1 = rr.RatingCubit(
      repository: rr.FakeRatingsRepository(),
      eventBus: EventBus(),
    );
    await anyShot(
      tester,
      rc1,
      rr.RatingScreen(config: const rr.RatingConfig(), onSkip: () {}),
      '/tmp/shots/r13.png',
      () async {
        rc1.loadFor('u1');
        rc1.startRating(
          const rr.RatingContext(
            orderId: 1039,
            restaurantName: 'مطعم الشرق',
            orderNumberLabel: '#١٠٣٩',
            deliveredLabel: 'اتسلّم أمس ٨:٤٠ م',
            courierName: 'محمد سامي',
            deliveryMinutes: 27,
          ),
        );
        rc1.setFoodRating(4);
        rc1.setCourierRating(5);
        rc1.setTip(10);
        rc1.toggleTag('الأكل طازج');
      },
    );
    final fc = rf.FavoritesCubit(
      repository: rf.FakeFavoritesRepository(),
      eventBus: EventBus(),
    );
    await anyShot(
      tester,
      fc,
      const rf.FavoritesScreen(config: rf.FavoritesConfig()),
      '/tmp/shots/r14.png',
      () => fc.loadFor('u1'),
    );
  });
  testWidgets('ro2', (tester) async {
    final cc = rco.CouponsCubit(
      repository: rco.FakeCouponsRepository(),
      eventBus: EventBus(),
    );
    await anyShot(
      tester,
      cc,
      const rco.CouponsScreen(config: rco.CouponsConfig()),
      '/tmp/shots/ro2.png',
      () => cc.loadFor('u1'),
    );
  });
  testWidgets('ro3 ro4', (tester) async {
    final lc = rl.LoyaltyCubit(
      repository: rl.FakeLoyaltyRepository(),
      eventBus: EventBus(),
    );
    await anyShot(
      tester,
      lc,
      const rl.LoyaltyScreen(config: rl.LoyaltyConfig()),
      '/tmp/shots/ro3.png',
      () => lc.loadFor('u1'),
    );
    final sc = rs.SupportCubit(
      repository: rs.FakeSupportRepository(),
      eventBus: EventBus(),
    );
    await anyShot(
      tester,
      sc,
      const rs.SupportScreen(config: rs.SupportConfig()),
      '/tmp/shots/ro4.png',
      () => sc.loadFor('u1'),
    );
  });
}

/// The delivered #١٠٤٣ from design r11, exact numbers and labels.
ro.Order _deliveredOrder() => ro.Order(
  id: 1043,
  restaurantName: 'مطعم الشرق',
  lines: [
    ro.OrderLine(
      itemName: 'برجر كلاسيك',
      quantity: 2,
      customization: 'وسط + جبنة زيادة + بيكون',
      unitPrice: 125,
    ),
    ro.OrderLine(
      itemName: 'شاورما عربي',
      quantity: 1,
      customization: 'ثومية زيادة',
      unitPrice: 70,
    ),
    ro.OrderLine(
      itemName: 'ميلك شيك لوتس',
      quantity: 1,
      customization: 'كريمة زيادة',
      unitPrice: 60,
    ),
  ],
  status: ro.OrderStatus.delivered,
  subtotal: 380,
  discount: 95,
  deliveryFee: 15,
  serviceFee: 5,
  total: 305,
  couponCode: 'SHARQ25',
  paymentLabel: 'فيزا تنتهي بـ ٤٢١٠',
  addressLabel: 'المنزل — ١٢ شارع التحرير، الدقي الدور ٣، شقة ٧',
  placedAt: DateTime.utc(2026, 11, 24, 20, 27),
  placedLabel: 'الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م',
);

/// The on-the-way order from design r10.
ro.Order _onTheWayOrder() => ro.Order(
  id: 1044,
  restaurantName: 'مطعم الشرق',
  lines: const [ro.OrderLine(itemName: 'برجر كلاسيك', quantity: 1)],
  status: ro.OrderStatus.onTheWay,
  total: 140,
  paymentLabel: 'فيزا ٤٢١٠',
  addressLabel: 'المنزل',
  placedAt: DateTime.utc(2026, 11, 26, 19, 58),
  placedLabel: 'الثلاثاء ٢٤ نوفمبر، ٩:٥٨ م',
  steps: const [
    ro.TrackingStep(
      label: 'تم تأكيد الطلب',
      timeLabel: '٩:٥٨ م',
      state: ro.TrackingStepState.done,
    ),
    ro.TrackingStep(
      label: 'جاري التحضير',
      timeLabel: '١٠:٠٤ م',
      state: ro.TrackingStepState.done,
    ),
    ro.TrackingStep(
      label: 'الطيار في الطريق',
      timeLabel: '١٠:١٣ م',
      state: ro.TrackingStepState.current,
    ),
    ro.TrackingStep(
      label: 'تم التسليم',
      timeLabel: 'متوقع ١٠:٢٥ م',
      state: ro.TrackingStepState.upcoming,
    ),
  ],
  courier: const ro.Courier(
    name: 'محمد سامي',
    rating: 4.9,
    vehicleLabel: 'دراجة نارية رقم ٤٥٢١',
  ),
);

void _noop() {}
