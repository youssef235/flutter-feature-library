import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';
import '../support/memory_apps_api.dart';

class _Stub extends FeatureModule {
  _Stub(this.id);
  @override
  final String id;
  @override
  String get title => id;
  @override
  Map<String, WidgetBuilder> get routes => const {};
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

/// Renders the review step on a wide screen after the rebuild: two columns of
/// cards filling the page, no empty strip beside them.
/// Run with `SHOTS=1 flutter test test/shots/review_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;

  setUpAll(() async {
    await loadShotFonts();
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = await File(f).readAsBytes();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }

    await load('Cairo', ['assets/fonts/Cairo.ttf']);
    await load('Alexandria', [
      'assets/fonts/Alexandria-SemiBold.ttf',
      'assets/fonts/Alexandria-Bold.ttf',
    ]);
    await load('IBMPlexSansArabic', [
      'assets/fonts/IBMPlexSansArabic-Regular.ttf',
      'assets/fonts/IBMPlexSansArabic-Medium.ttf',
      'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    ]);
  });

  testWidgets('the review fills a wide page in two columns', (tester) async {
    Directory('/tmp/shots').createSync(recursive: true);
    final t = AppTemplate.all.firstWhere((t) => t.id == 'store');
    final ids = {...AppTemplate.core, ...t.components};
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: NewAppWizard(
            features: [for (final id in ids) _Stub(id)],
            store: AppsStore.memory(api: MemoryAppsApi()),
            initial: t,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('التالي').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byKey(const Key('wizard.name.field')), 'متجر ورد');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('التالي').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('/tmp/shots/review-wide.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
    });
  });
}
