import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:feature_catalog/feature_catalog.dart' as rc;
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
  setUpAll(loadShotFonts);

  testWidgets('b1 home', (tester) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
        repository: FakeBookingCatalogRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(
              value: cubit,
              child: const BookingHomeScreen(config: BookingCatalogConfig()))),
      const Size(390, 844),
      '/tmp/shots/b1.png',
      before: cubit.load,
    );
    await bus.dispose();
  });

  Future<void> catalogShot(WidgetTester tester, Widget screen, String out,
      Future<void> Function(BookingCatalogCubit) prep) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
        repository: FakeBookingCatalogRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: cubit, child: screen)),
      const Size(390, 844),
      out,
      before: () => prep(cubit),
    );
    await bus.dispose();
  }

  testWidgets('b2 service', (tester) async {
    await catalogShot(tester, const BookingServiceScreen(), '/tmp/shots/b2.png',
        (c) async {
      await c.load();
      await c.openService('bsvc-haircut');
      c.selectPackage(1);
    });
  });

  testWidgets('b3 specialist', (tester) async {
    await catalogShot(
        tester, const BookingSpecialistScreen(), '/tmp/shots/b3.png', (c) async {
      await c.load();
      await c.openSpecialist('bsp-karem');
    });
  });

  Future<void> flowShot(WidgetTester tester, Widget screen, String out,
      Future<void> Function(BookingFlowCubit) prep) async {
    final bus = EventBus();
    final cubit = BookingFlowCubit(
        repository: FakeBookingFlowRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: cubit, child: screen)),
      const Size(390, 844),
      out,
      before: () async {
        await cubit.startFlow(
            serviceId: 'bsvc-haircut',
            packageName: 'حلاقة + ذقن',
            specialistName: 'كريم عادل',
            venueName: 'صالون إليجانس',
            durationMin: 45,
            priceEgp: 120);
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
        (c) async {});
  });
  testWidgets('b5 slots', (tester) async {
    await flowShot(
        tester,
        const BookingSlotsScreen(config: flowCfg, userId: 'u1'),
        '/tmp/shots/b5.png',
        (c) async => c.selectSlot('٦:٠٠'));
  });
  testWidgets('b6 confirm', (tester) async {
    await flowShot(
        tester,
        const BookingConfirmScreen(config: flowCfg, userId: 'u1'),
        '/tmp/shots/b6.png',
        (c) async {
      c.selectSlot('٦:٠٠');
      c.confirmSlot();
    });
  });

  Future<void> myShot(WidgetTester tester, Widget screen, String out,
      Future<void> Function(MyBookingsCubit) prep) async {
    final bus = EventBus();
    final cubit = MyBookingsCubit(
        repository: FakeMyBookingsRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: cubit, child: screen)),
      const Size(390, 844),
      out,
      before: () => prep(cubit),
    );
    await bus.dispose();
  }

  testWidgets('b7 my bookings', (tester) async {
    await myShot(
        tester,
        const MyBookingsScreen(config: MyBookingsConfig(), userId: 'u1'),
        '/tmp/shots/b7.png',
        (c) => c.loadFor('u1'));
  });
  testWidgets('b8 detail', (tester) async {
    await myShot(
        tester,
        const MyBookingDetailScreen(config: MyBookingsConfig(), userId: 'u1'),
        '/tmp/shots/b8.png',
        (c) => c.openDetail('u1', 'bk-1024'));
  });

  Future<void> anyShot<C extends StateStreamableSource<Object?>>(
      WidgetTester tester, C cubit, Widget screen, String out,
      Future<void> Function() prep) async {
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider<C>.value(value: cubit, child: screen)),
      const Size(390, 844),
      out,
      before: prep,
    );
  }

  testWidgets('b9-b11 bo1 bo2 b10', (tester) async {
    final bus = EventBus();
    final rem = BookingRemindersCubit(
        repository: FakeBookingRemindersRepository(), eventBus: bus);
    await anyShot(
        tester,
        rem,
        const BookingRemindersScreen(
            config: BookingRemindersConfig(), userId: 'u1'),
        '/tmp/shots/b9.png',
        () => rem.loadFor('u1'));
    final rate = BookingRatingCubit(
        repository: FakeBookingRatingRepository(), eventBus: bus)
      ..startReview(const ReviewTarget(
          bookingId: 'bk-1',
          title: 'إيه رأيك في حلاقة النهاردة؟',
          subtitle: 'كريم عادل — صالون إليجانس — ٦:٠٠ م'));
    rate.setStars(5);
    rate.toggleTag('النضافة');
    rate.toggleTag('الدقة في الميعاد');
    rate.setTip(20);
    await anyShot(
        tester,
        rate,
        const BookingRatingScreen(
            config: BookingRatingConfig(), userId: 'u1'),
        '/tmp/shots/b10.png',
        () async {});
    final search = BookingSearchCubit(
        repository: FakeBookingSearchRepository(), eventBus: bus);
    await anyShot(
        tester,
        search,
        const BookingSearchScreen(config: BookingSearchConfig()),
        '/tmp/shots/b11.png',
        () => search.searchFor('سبا'));
    final br = BookingBranchesCubit(
        repository: FakeBookingBranchesRepository(), eventBus: bus);
    await anyShot(
        tester,
        br,
        const BookingBranchesScreen(config: BookingBranchesConfig()),
        '/tmp/shots/bo1.png',
        () => br.load());
    final chat = BookingChatCubit(
        repository: FakeBookingChatRepository(), eventBus: bus);
    await anyShot(
        tester,
        chat,
        const BookingChatScreen(config: BookingChatConfig(), userId: 'u1'),
        '/tmp/shots/bo2.png',
        () => chat.loadFor('u1'));
  });

  testWidgets('s1 store home', (tester) async {
    final bus = EventBus();
    final c = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(), eventBus: bus);
    await anyShot(
        tester,
        c,
        const StoreHomeScreen(config: StoreCatalogConfig()),
        '/tmp/shots/s1.png',
        () => c.load());
  });

  testWidgets('s2 s3 store', (tester) async {
    final bus = EventBus();
    final c = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreCategoriesScreen(),
        '/tmp/shots/s2.png', () => c.load());
    final c2 = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(), eventBus: bus);
    await anyShot(tester, c2, const StoreListingScreen(), '/tmp/shots/s3.png',
        () async {
      await c2.load();
      await c2.openCategory(c2.state.home!.categories.first);
    });
  });

  testWidgets('s4 s5 store', (tester) async {
    final bus = EventBus();
    final c = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreProductScreen(), '/tmp/shots/s4.png',
        () => c.openProduct('sp-air-runner'));
    final c2 = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(), eventBus: bus);
    await anyShot(tester, c2, const StoreSearchScreen(), '/tmp/shots/s5.png',
        () async {});
  });

  testWidgets('s6 s7 cart', (tester) async {
    final bus = EventBus();
    final c = StoreCartCubit(
        repository: FakeStoreCartRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreCartScreen(), '/tmp/shots/s6.png',
        () => c.loadFor('u1'));
    final c2 = StoreCartCubit(
        repository: FakeStoreCartRepository(), eventBus: bus);
    await anyShot(tester, c2, const StoreCheckoutScreen(),
        '/tmp/shots/s7.png', () => c2.loadFor('u1'));
  });

  testWidgets('s9 payment', (tester) async {
    final bus = EventBus();
    final c = StorePaymentCubit(
        repository: FakeStorePaymentRepository(), eventBus: bus);
    await anyShot(tester, c, const StorePaymentScreen(), '/tmp/shots/s9.png',
        () async {
      await c.loadFor('u1', total: 4292);
      c.select(StorePaymentChoice.installments);
    });
  });

  testWidgets('s11 orders', (tester) async {
    final bus = EventBus();
    final c = StoreOrdersCubit(
        repository: FakeStoreOrdersRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreOrdersScreen(userId: 'u1'),
        '/tmp/shots/s11.png', () => c.loadFor('u1'));
  });

  testWidgets('s12 tracking', (tester) async {
    final bus = EventBus();
    final c = StoreOrdersCubit(
        repository: FakeStoreOrdersRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreTrackingScreen(), '/tmp/shots/s12.png',
        () => c.openTracking('u1', 'SH-2841'));
  });

  testWidgets('s10 confirmed', (tester) async {
    await shoot(
      tester,
      const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: StoreOrderConfirmedScreen(
              customerName: 'يوسف',
              orderNumber: 'SH-2841',
              itemCount: 4,
              total: 4292,
              etaLabel: 'السبت ٢٨ نوفمبر - الاثنين ٣٠',
              courier: 'أرامكس',
              onTrack: _noop,
              onContinueShopping: _noop)),
      const Size(390, 844),
      '/tmp/shots/s10.png',
    );
  });

  testWidgets('s13 reviews', (tester) async {
    final bus = EventBus();
    final c = StoreReviewsCubit(
        repository: FakeStoreCatalogRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreReviewsScreen(), '/tmp/shots/s13.png',
        () => c.loadFor('sp-air-runner'));
  });

  testWidgets('so1 favorites', (tester) async {
    final bus = EventBus();
    final c = StoreFavoritesCubit(
        repository: FakeStoreFavoritesRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreFavoritesScreen(userId: 'u1'),
        '/tmp/shots/so1.png', () => c.loadFor('u1'));
  });

  testWidgets('so2 coupons', (tester) async {
    final bus = EventBus();
    final c = StoreCouponsCubit(
        repository: FakeStoreCouponsRepository(), eventBus: bus);
    await anyShot(tester, c, const StoreCouponsScreen(userId: 'u1'),
        '/tmp/shots/so2.png', () => c.loadFor('u1'));
  });

  testWidgets('so3 support', (tester) async {
    final bus = EventBus();
    final c = StoreSupportCubit(
        repository: FakeStoreSupportRepository(), eventBus: bus);
    await anyShot(
        tester,
        c,
        const StoreSupportScreen(config: StoreSupportConfig()),
        '/tmp/shots/so3.png',
        () => c.loadFor('u1'));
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
              title: store ? 'عناوين الشحن' : 'العناوين المحفوظة'),
          store ? '/tmp/shots/s8.png' : '/tmp/shots/ro1.png', () async {
        await repo.add('u1', 'المنزل',
            '١٢ شارع التحرير، الدور ٣، شقة ٧ — الدقي، الجيزة',
            phone: '٠١١٢٢١١٨٧٧٩');
        await repo.add('u1', 'الشغل', 'برج النيل سيتي، الدور ١٢ — كورنيش النيل',
            note: store ? 'الاستقبال يستلم نيابة عني' : null);
        await repo.add('u1', 'بيت العيلة', '٤٥ شارع جامعة الدول، المهندسين');
        await c.loadFor('u1');
      });
    });
  }

  testWidgets('r2 menu', (tester) async {
    final bus = EventBus();
    final c = rc.CatalogCubit(
        repository: const rc.FakeCatalogRepository(), eventBus: bus);
    await anyShot(
        tester,
        c,
        rc.MenuScreen(
            onItemTap: (_) {},
            onSearch: () {},
            cartBar: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: GradientButton(
                    label: 'عرض السلة — ٣ أصناف (٢٤٥ ج)', onPressed: () {}))),
        '/tmp/shots/r2.png',
        () => c.load(rc.FakeCatalogRepository.demoRestaurantId));
  });

  testWidgets('r3 dish', (tester) async {
    final bus = EventBus();
    final c = rc.CatalogCubit(
        repository: const rc.FakeCatalogRepository(), eventBus: bus);
    await anyShot(tester, c, rc.DishDetailScreen(onAdded: () {}),
        '/tmp/shots/r3.png', () async {
      await c.load(rc.FakeCatalogRepository.demoRestaurantId);
      c.openItem('item-classic-burger');
      c.selectSize('size-m');
      c.toggleExtra('extra-cheese');
      c.toggleExtra('extra-bacon');
      c.setQuantity(2);
    });
  });
}
void _noop() {}
