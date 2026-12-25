/// The English build, rendered at the phone width the owner's customers use.
///
/// Every shot in this folder was Arabic; nothing showed what an English app
/// looks like on a 390-wide phone. Run with
/// `SHOTS=1 flutter test test/shots/english_shots_test.dart`.
library;

import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/build_config.dart';
import 'package:banna_app/feature_settings_values.dart';
import 'package:banna_app/preview_wiring.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);
  tearDown(() {
    AppMoney.reset();
    BuildConfig.embedFeatureSettings = FeatureValues.empty;
    MidnightThemeConfig.light = false;
  });

  Future<void> shoot(WidgetTester tester, Widget home, String name) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    MidnightThemeConfig.light = true;
    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(useMaterial3: true, fontFamily: 'IBMPlexSansArabic'),
          home: home,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    Directory('/tmp/shots-english').createSync(recursive: true);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      await File('/tmp/shots-english/$name.png')
          .writeAsBytes(data!.buffer.asUint8List());
    });
  }

  testWidgets('the cart in English', (tester) async {
    final cubit = StoreCartCubit(
      repository: previewStoreCartRepository(seeded: true),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('preview'));
    await shoot(
      tester,
      BlocProvider.value(value: cubit, child: const StoreCartScreen()),
      'cart-en',
    );
  });

  testWidgets('the orders list in English', (tester) async {
    final bus = EventBus();
    final cubit = OrdersCubit(
      repository: FakeOrdersRepository(),
      eventBus: bus,
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: OrdersScreen(onOpenOrder: (_) {}),
      ),
      'orders-en',
    );
  });

  testWidgets('the orders checkout in English', (tester) async {
    final bus = EventBus();
    final cubit = OrdersCubit(
      repository: FakeOrdersRepository(),
      eventBus: bus,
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
    await shoot(
      tester,
      BlocProvider.value(value: cubit, child: const CheckoutScreen()),
      'checkout-en',
    );
  });

  testWidgets('the product page in English', (tester) async {
    final bus = EventBus();
    final cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await shoot(
      tester,
      BlocProvider.value(value: cubit, child: const StoreProductScreen()),
      'product-en',
    );
  });

  testWidgets('the booking confirm step in English', (tester) async {
    final bus = EventBus();
    final cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: bus,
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
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const BookingConfirmScreen(
          config: BookingFlowConfig(),
          userId: 'u1',
        ),
      ),
      'booking-confirm-en',
    );
  });

  testWidgets('the store home in English', (tester) async {
    final bus = EventBus();
    final cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
    await tester.runAsync(() => cubit.load());
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const StoreHomeScreen(config: StoreCatalogConfig()),
      ),
      'store-home-en',
    );
  });

  testWidgets('the booking slots step in English', (tester) async {
    final bus = EventBus();
    final cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: bus,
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
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const BookingSlotsScreen(
          config: BookingFlowConfig(),
          userId: 'u1',
        ),
      ),
      'booking-slots-en',
    );
  });

  testWidgets('my bookings in English', (tester) async {
    final bus = EventBus();
    final cubit = MyBookingsCubit(
      repository: FakeMyBookingsRepository(),
      eventBus: bus,
    );
    await tester.runAsync(() => cubit.loadFor('u1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const MyBookingsScreen(config: MyBookingsConfig(), userId: 'u1'),
      ),
      'my-bookings-en',
    );
  });

  testWidgets('loyalty in English', (tester) async {
    final bus = EventBus();
    final cubit = LoyaltyCubit(
      repository: FakeLoyaltyRepository(),
      eventBus: bus,
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const LoyaltyScreen(config: LoyaltyConfig()),
      ),
      'loyalty-en',
    );
  });
}
