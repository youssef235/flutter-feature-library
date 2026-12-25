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
import 'package:feature_orders/feature_orders.dart';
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
          theme: ThemeData(useMaterial3: true),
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
      await File(
        '/tmp/shots-english/$name.png',
      ).writeAsBytes(data!.buffer.asUint8List());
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
    final cubit = OrdersCubit(repository: FakeOrdersRepository(), eventBus: bus);
    await tester.runAsync(() => cubit.loadFor('u-1'));
    await shoot(
      tester,
      BlocProvider.value(value: cubit, child: OrdersScreen(onOpenOrder: (_) {})),
      'orders-en',
    );
  });
}
