/// Every customer screen on the narrowest phone an owner's customers use.
///
/// English words are longer than the Arabic ones they replace, so a row that
/// fits in Arabic can overflow once the app is in English. Each screen is
/// rendered in both languages at 390 and at 320 wide, with the app's real
/// fonts loaded, and any overflow fails.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/preview_wiring.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _render(
  WidgetTester tester,
  Widget home, {
  double width = 390,
  String lang = 'en',
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  AppMoney.apply(languageCode: lang);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: home,
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

/// The app's own faces: a box-glyph test font has different metrics, so an
/// overflow measured with it says nothing about a phone.
Future<void> _fonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = await File(p).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Alexandria', [
    'assets/fonts/Alexandria-SemiBold.ttf',
    'assets/fonts/Alexandria-Bold.ttf',
  ]);
  await load('IBMPlexSansArabic', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
  ]);
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load('MaterialIcons', [
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

void main() {
  setUpAll(_fonts);
  setUp(() => MidnightThemeConfig.light = true);
  tearDown(() {
    AppMoney.reset();
    MidnightThemeConfig.light = false;
  });

  for (final lang in <String>['en', 'ar']) {
  for (final width in <double>[390, 320]) {
    testWidgets('the cart has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = StoreCartCubit(
        repository: previewStoreCartRepository(seeded: true),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('preview'));
      await _render(
        tester,
        BlocProvider.value(value: cubit, child: const StoreCartScreen()),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the orders list has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u-1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: OrdersScreen(onOpenOrder: (_) {}),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the checkout has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u-1'));
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(
        const CheckoutCart(
          restaurantName: 'مطعم الشرق',
          lines: [OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
          subtotal: 250,
          deliveryFee: 15,
          serviceFee: 5,
        ),
      );
      await _render(
        tester,
        BlocProvider.value(value: cubit, child: const CheckoutScreen()),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the product page has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
      await _render(
        tester,
        BlocProvider.value(value: cubit, child: const StoreProductScreen()),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the store home has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = StoreCatalogCubit(
        repository: FakeStoreCatalogRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.load());
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the booking slots step has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = BookingFlowCubit(
        repository: FakeBookingFlowRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(
        () => cubit.startFlow(
          serviceId: 'bsvc-haircut',
          packageName: 'حلاقة + ذقن',
          specialistName: 'كريم عادل',
          venueName: 'صالون إليجانس',
          durationMin: 45,
          priceEgp: 120,
        ),
      );
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const BookingSlotsScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
          ),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the booking confirm step has no overflow in $lang at '
        '$width', (tester) async {
      final cubit = BookingFlowCubit(
        repository: FakeBookingFlowRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(
        () => cubit.startFlow(
          serviceId: 'bsvc-haircut',
          packageName: 'حلاقة + ذقن',
          specialistName: 'كريم عادل',
          venueName: 'صالون إليجانس',
          durationMin: 45,
          priceEgp: 120,
        ),
      );
      cubit.selectSlot('٦:٠٠');
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const BookingConfirmScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
          ),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('my bookings has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = MyBookingsCubit(
        repository: FakeMyBookingsRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const MyBookingsScreen(
            config: MyBookingsConfig(),
            userId: 'u1',
          ),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('loyalty has no overflow in $lang at $width', (tester) async {
      final cubit = LoyaltyCubit(
        repository: FakeLoyaltyRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u-1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const LoyaltyScreen(config: LoyaltyConfig()),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });
  }
  }
}
