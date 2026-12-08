import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/templates_page.dart';
import 'package:banna_app/ui/pui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

Future<void> _shot(WidgetTester tester, Size size, String name) async {
  tester.view.physicalSize = size;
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
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: TemplateStep(
                    selected: AppTemplate.all.firstWhere(
                      (t) => t.id == 'restaurant',
                    ),
                    onPick: (_) {},
                    onContinue: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  // The art is decoded off the test's fake clock, so it has to be warmed in
  // real async time before the frame is captured.
  final ctx = tester.element(find.byType(TemplateStep));
  await tester.runAsync(() async {
    for (final id in const ['bookings', 'store', 'restaurant']) {
      await precacheImage(AssetImage('assets/templates/$id.webp'), ctx);
    }
  });
  await tester.pump(const Duration(milliseconds: 150));
  await tester.pump(const Duration(milliseconds: 150));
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

void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  testWidgets('the template wheel on a wide screen', (tester) async {
    await _shot(tester, const Size(1360, 980), 'template_step');
  });

  testWidgets('the template wheel on a phone', (tester) async {
    await _shot(tester, const Size(430, 900), 'template_step_phone');
  });
}
