/// Every customer screen on the narrowest phone an owner's customers use.
///
/// English words are longer than the Arabic ones they replace, so a row that
/// fits in Arabic can overflow once the app is in English. Each screen is
/// rendered in both languages at 390 and at 320 wide, with the app's real
/// fonts loaded, and any overflow fails.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/preview_wiring.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_prescription/feature_prescription.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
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
    testWidgets('the coupons wallet has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = StoreCouponsCubit(
        repository: FakeStoreCouponsRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const StoreCouponsScreen(userId: 'u1'),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('favourites has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = StoreFavoritesCubit(
        repository: FakeStoreFavoritesRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const StoreFavoritesScreen(userId: 'u1'),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the payment method step has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = StorePaymentCubit(
        repository: FakeStorePaymentRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u1', total: 4292));
      cubit.select(StorePaymentChoice.installments);
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the enquiry chat has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = BookingChatCubit(
        repository: FakeBookingChatRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const BookingChatScreen(
            config: BookingChatConfig(),
            userId: 'u1',
          ),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the booking rating has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = BookingRatingCubit(
        repository: FakeBookingRatingRepository(),
        eventBus: EventBus(),
      );
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: BookingRatingScreen(
            config: BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('booking reminders has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = BookingRemindersCubit(
        repository: FakeBookingRemindersRepository(),
        eventBus: EventBus(),
      );
      await tester.runAsync(() => cubit.loadFor('u1'));
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const BookingRemindersScreen(
            config: BookingRemindersConfig(),
            userId: 'u1',
          ),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('booking search has no overflow in $lang at $width', (
      tester,
    ) async {
      final cubit = BookingSearchCubit(
        repository: FakeBookingSearchRepository(),
        eventBus: EventBus(),
      );
      await _render(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(config: BookingSearchConfig()),
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the prescription upload has no overflow in $lang at $width', (
      tester,
    ) async {
      await _render(
        tester,
        PrescriptionUploadScreen(
          repository: FakePrescriptionRepository(),
          userId: 'u1',
          number: 'SO-1043',
          pick: () async => null,
        ),
        width: width,
        lang: lang,
      );
      expect(tester.takeException(), isNull);
    });
  }
  }
}
