/// The checkout's note field on a 320-wide phone.
///
/// Its hint was «A note for the restaurant or the courier (optional)...» and
/// on a small phone it was cut to «A note for the restaurant or the courier
/// (opti…». The hint now fits, and this test reads the rendered paragraph to
/// keep it that way.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String _font(String name) {
  var dir = Directory.current;
  for (var i = 0; i < 5; i++) {
    for (final prefix in ['assets/fonts', 'app/assets/fonts']) {
      final file = File('${dir.path}/$prefix/$name');
      if (file.existsSync()) return file.path;
    }
    dir = dir.parent;
  }
  throw StateError('no font $name near ${Directory.current.path}');
}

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
    _font('Alexandria-SemiBold.ttf'),
    _font('Alexandria-Bold.ttf'),
  ]);
  await load('IBMPlexSansArabic', [
    _font('IBMPlexSansArabic-Regular.ttf'),
    _font('IBMPlexSansArabic-Medium.ttf'),
    _font('IBMPlexSansArabic-SemiBold.ttf'),
  ]);
}

void main() {
  setUpAll(_fonts);
  tearDown(AppMoney.reset);

  testWidgets('the note hint fits a 320-wide phone', (tester) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = OrdersCubit(repository: FakeOrdersRepository(), eventBus: bus);
    addTearDown(cubit.close);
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

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, fontFamily: 'IBMPlexSansArabic'),
        home: BlocProvider.value(value: cubit, child: const CheckoutScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final hint = OrdersStrings.forAppLanguage.notesHint;
    final paragraph = tester.renderObject<RenderParagraph>(find.text(hint));
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: 'the hint is cut off: «$hint»',
    );
  });
}
