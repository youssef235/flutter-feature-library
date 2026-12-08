import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/pui.dart';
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

/// Renders the identity step (the app's name and icon) to /tmp/shots at a
/// wide and a narrow width.
/// Run with `SHOTS=1 flutter test test/shots/identity_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(() async {
    await loadShotFonts();
    // The dashboard's own faces: Alexandria for display, IBM Plex for text.
    Future<void> load(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        final bytes = await File(path).readAsBytes();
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
  });

  for (final (label, size) in [
    ('wide', const Size(1600, 1150)),
    ('narrow', const Size(430, 950)),
  ]) {
    testWidgets('identity step $label', (tester) async {
      Directory('/tmp/shots').createSync(recursive: true);
      final t = AppTemplate.all.firstWhere((e) => e.id == 'store');
      final ids = {...AppTemplate.core, ...t.components};
      final store = AppsStore.memory(api: MemoryAppsApi());
      final features = [for (final id in ids) _Stub(id)];
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: Pui.theme(),
            home: NewAppWizard(features: features, store: store, initial: t),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(EditableText), 'تطبيقي');
      await tester.tap(find.textContaining('التالي'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.enterText(
        find.byKey(const Key('wizard.name.field')),
        'متجر النور',
      );
      await tester.pump(const Duration(milliseconds: 300));
      Future<void> snap(String name) => tester.runAsync(() async {
        final b = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('shot')),
        );
        final img = await b.toImage(pixelRatio: 1);
        final d = await img.toByteData(format: ImageByteFormat.png);
        await File('/tmp/shots/$name.png').writeAsBytes(d!.buffer.asUint8List());
      });
      await snap('identity_$label');
      // The fourth preset (برتقالي): the phone beside the form must take the
      // colour, that is the proof the pick reaches the preview.
      await tester.tap(find.byKey(const Key('preset_3')));
      await tester.pump(const Duration(milliseconds: 300));
      await snap('identity_${label}_orange');
      // The review: four cards and the phone, not a column of text.
      await tester.tap(find.textContaining('التالي'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await snap('review_$label');
    });
  }
}
