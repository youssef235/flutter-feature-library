/// The price on a favourites card, in English, on a 390-wide phone.
///
/// The card's price row gave the price and the rating equal shares, so the
/// English «125 EGP» (three letters, not two) was cut to «125 E…». The price
/// now gets three quarters of the row; this test reads the rendered paragraph
/// and fails if the price is still being cut.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The app's font files, found from wherever the test is run: the app's own
/// test run starts in `app/`, a feature's run starts in `features/<name>/`.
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
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load('MaterialIcons', [
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

void main() {
  setUpAll(_fonts);
  tearDown(AppMoney.reset);

  testWidgets('an English price is not cut off on a favourites card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    AppMoney.apply(languageCode: 'en');
    final cubit = FavoritesCubit(
      repository: FakeFavoritesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, fontFamily: 'IBMPlexSansArabic'),
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(config: FavoritesConfig()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final prices = tester
        .widgetList<Text>(find.byType(Text))
        .where((t) => (t.data ?? '').endsWith('EGP'))
        .toList();
    expect(prices, isNotEmpty, reason: 'no price on screen to measure');

    for (final price in prices) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(price.data!),
      );
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason: '«${price.data}» is cut off on a card',
      );
    }
  });
}
