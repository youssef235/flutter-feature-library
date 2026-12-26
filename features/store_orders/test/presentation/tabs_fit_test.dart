/// The order tabs stay readable on a 320-wide phone in English.
///
/// Six English labels in one row shrank each to a few pixels; a narrow screen
/// now wraps them onto two rows at the app's own size.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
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

  testWidgets('the tabs read at full size on a 320-wide phone', (tester) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, fontFamily: 'IBMPlexSansArabic'),
        home: BlocProvider.value(
          value: cubit,
          child: const StoreOrdersScreen(userId: 'u1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final first = tester.getRect(find.text('All'));
    // «On the way» is also a status badge on a card; the tab comes first.
    final second = tester.getRect(find.text('On the way').first);
    expect(
      second.top,
      greaterThan(first.top),
      reason: 'the tabs are squeezed into one row',
    );
    expect(
      second.height,
      greaterThan(9),
      reason: 'the label is scaled down to an unreadable size',
    );
  });
}
