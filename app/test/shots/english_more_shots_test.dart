/// More English screens, rendered at the phone width the owner's customers
/// use. Run with `SHOTS=1 flutter test test/shots/english_more_shots_test.dart`.
library;

import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_prescription/feature_prescription.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_support/feature_support.dart';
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

void _noop() {}

void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);
  tearDown(() {
    AppMoney.reset();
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

  testWidgets('addresses in English', (tester) async {
    final cubit = AddressesCubit(
      repository: FakeAddressesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const AddressesScreen(config: AddressesConfig()),
      ),
      'addresses-en',
    );
  });

  testWidgets('coupons in English', (tester) async {
    final cubit = CouponsCubit(
      repository: FakeCouponsRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const CouponsScreen(config: CouponsConfig()),
      ),
      'coupons-en',
    );
  });

  testWidgets('favourites in English', (tester) async {
    final cubit = FavoritesCubit(
      repository: FakeFavoritesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const FavoritesScreen(config: FavoritesConfig()),
      ),
      'favorites-en',
    );
  });

  testWidgets('the inbox in English', (tester) async {
    final cubit = NotificationsCubit(
      repository: FakeNotificationsRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.load('u1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const NotificationsScreen(strings: NotificationsStrings.en),
      ),
      'notifications-en',
    );
  });

  testWidgets('support chat in English', (tester) async {
    final cubit = SupportCubit(
      repository: FakeSupportRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: SupportScreen(
          config: const SupportConfig(),
          nameOf: () => 'Sharq',
        ),
      ),
      'support-en',
    );
  });

  testWidgets('the rating screen in English', (tester) async {
    final cubit = RatingCubit(
      repository: FakeRatingsRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() async => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(
        value: cubit,
        child: RatingScreen(config: const RatingConfig(), onSkip: _noop),
      ),
      'rating-en',
    );
  });

  testWidgets('the order confirmed screen in English', (tester) async {
    await shoot(
      tester,
      const StoreOrderConfirmedScreen(
        customerName: 'Youssef',
        orderNumber: 'SO-2841',
        itemCount: 4,
        total: 4292,
        etaLabel: 'Sat 28 Nov - Mon 30',
        courier: 'Aramex',
        onTrack: _noop,
        onContinueShopping: _noop,
      ),
      'order-confirmed-en',
    );
  });

  testWidgets('the prescription upload in English', (tester) async {
    await shoot(
      tester,
      PrescriptionUploadScreen(
        repository: FakePrescriptionRepository(),
        userId: 'u1',
        number: 'SO-1043',
        pick: () async => null,
      ),
      'prescription-en',
    );
  });
}
