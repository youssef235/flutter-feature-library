import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadFonts() async {
  final faces = <String, List<String>>{
    'Alexandria': [
      '../../app/assets/fonts/Alexandria-SemiBold.ttf',
      '../../app/assets/fonts/Alexandria-Bold.ttf',
    ],
    'IBMPlexSansArabic': [
      '../../app/assets/fonts/IBMPlexSansArabic-Regular.ttf',
      '../../app/assets/fonts/IBMPlexSansArabic-Medium.ttf',
      '../../app/assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    ],
  };
  for (final entry in faces.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    }
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(
            '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

void main() {
  testWidgets('shot store cart scenarios', (tester) async {
    final shot = Platform.environment['SHOT'] ?? 'cart';
    MidnightThemeConfig.light = Platform.environment['SHOT_MODE'] != 'dark';
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    final cubit = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: bus,
    );
    final key = GlobalKey();
    await tester.runAsync(() async {
      await _loadFonts();
      await cubit.loadFor('u1');
      if (shot == 'empty') {
        await cubit.clear();
      } else if (shot == 'many') {
        for (final id in const [
          'sp-cloud-walk',
          'sp-night-vapor',
          'sp-trail-pro',
          'sp-flex-runner',
          'sp-pro-light-buds',
          'sp-air-runner',
          'sp-oversize-tee',
        ]) {
          await cubit.addProduct(
            productId: id,
            quantity: 1,
            sizeLabel: '٤٢',
            colorLabel: 'أسود',
          );
        }
      }
    });
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(
            value: cubit,
            child: shot == 'checkout'
                ? const StoreCheckoutScreen()
                : const StoreCartScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('/downloads/cart_$shot.png').writeAsBytesSync(
      bytes!.buffer.asUint8List(),
    );
    bus.dispose();
  });
}
