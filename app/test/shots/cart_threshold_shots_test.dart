import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/build_config.dart';
import 'package:banna_app/feature_settings_values.dart';
import 'package:banna_app/preview_wiring.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The preview's cart at the owner's threshold and at the default.
/// Run with `SHOTS=1 flutter test test/shots/cart_threshold_shots_test.dart`.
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
  tearDown(() => BuildConfig.embedFeatureSettings = FeatureValues.empty);

  Future<void> shoot(WidgetTester tester, String fs, String name) async {
    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    MidnightThemeConfig.light = true;
    addTearDown(() => MidnightThemeConfig.light = false);
    BuildConfig.embedFeatureSettings = FeatureValues.fromQuery(fs);

    // The preview's own wiring: the fake the embedded preview builds, priced
    // with the threshold the owner chose.
    final cubit = StoreCartCubit(
      repository: previewStoreCartRepository(seeded: true),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('preview'));
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(useMaterial3: true),
          home: BlocProvider.value(
            value: cubit,
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: StoreCartScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    Directory('/tmp/shots').createSync(recursive: true);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      await File('/tmp/shots/$name.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
    });
  }

  testWidgets('cart at the owner threshold', (tester) async {
    await shoot(
      tester,
      'store_cart.free_shipping_threshold:3000',
      'cart_threshold_3000',
    );
  });

  testWidgets('cart at the manifest default', (tester) async {
    await shoot(tester, '', 'cart_threshold_5000');
  });
}
