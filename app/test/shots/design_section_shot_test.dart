import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/design_section.dart';
import 'package:banna_app/ui/pui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_apps_api.dart';

/// Loads the four bundled families so the font chips are read in their own
/// type, the way the owner sees them.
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
  await load('Cairo', ['assets/fonts/Cairo.ttf']);
  await load('NotoSansArabic', ['assets/fonts/NotoSansArabic.ttf']);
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

  testWidgets('the design section', (tester) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u-1');
    await tester.runAsync(() => pumpEventQueue());
    final app = await store.create(
      name: 'متجر',
      template: AppTemplate.all.first,
      components: const [],
    );

    tester.view.physicalSize = const Size(1100, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: Pui.theme(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: Pui.bg,
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: DesignSection(store: store, app: app),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    Directory('/tmp/shots').createSync(recursive: true);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      await File(
        '/tmp/shots/design_section.png',
      ).writeAsBytes(data!.buffer.asUint8List());
    });
  });
}
