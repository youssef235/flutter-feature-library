import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:banna_app/shell/app_config.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final bytes = File(p).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

const _plain = <String, dynamic>{
  'mode': 'light',
  'primaryColor': '#111418',
  'secondaryColor': '#6B7280',
  'cardColor': '#FFFFFF',
  'backgroundColor': '#FFFFFF',
  'surface': '#FFFFFF',
  'onPrimary': '#FFFFFF',
  'isDefault': true,
};

const _green = <String, dynamic>{
  'mode': 'light',
  'primaryColor': '#16A34A',
  'secondaryColor': '#0EA5E9',
  'cardColor': '#FFFFFF',
  'backgroundColor': '#F3F7FF',
  'surface': '#FFFFFF',
  'onPrimary': '#FFFFFF',
  'isDefault': false,
};

Future<void> shot(
  WidgetTester tester,
  Map<String, dynamic> theme,
  String path,
) async {
  await _font('Alexandria', ['assets/fonts/Alexandria-SemiBold.ttf']);
  await _font('IBMPlexSansArabic', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
  ]);
  await _font('MaterialIcons', [
    '/home/sandbox/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  tester.view.physicalSize = const Size(430, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  MidnightThemeConfig.reset();
  applyServerTheme(theme);
  final bus = EventBus();
  final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  final auth = AuthFeature()..init(ctx);
  final catalog = StoreCatalogFeature(repository: FakeStoreCatalogRepository())
    ..init(ctx);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: GeneratedApp(
        template: 'store',
        eventBus: bus,
        features: <FeatureModule>[auth, catalog],
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    await auth.cubit.signIn('user@banna.app', 'password123');
  });
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 70)),
    );
    await tester.pump(const Duration(milliseconds: 70));
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('shot')),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(data!.buffer.asUint8List());
  // ignore: avoid_print
  print('shot $path exception: ${tester.takeException()}');
}

void main() {
  final which = Platform.environment['THEME'] ?? 'plain';
  testWidgets('theme $which', (tester) async {
    await shot(
      tester,
      which == 'green' ? _green : _plain,
      '/downloads/theme_$which.png',
    );
  });
}
