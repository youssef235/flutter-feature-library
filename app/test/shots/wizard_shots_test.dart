import 'dart:io';
import 'dart:ui';

import 'package:flutter/rendering.dart';

import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';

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

/// Renders the wizard's component step to /tmp/shots.
/// Run with `SHOTS=1 flutter test test/shots/wizard_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(loadShotFonts);

  for (final t in AppTemplate.all) {
    testWidgets('components step ${t.id}', (tester) async {
      Directory('/tmp/shots').createSync(recursive: true);
      final ids = {...AppTemplate.core, ...t.components};
      final store = AppsStore.memory();
      final features = [for (final id in ids) _Stub(id)];
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: NewAppWizard(features: features, store: store, initial: t),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(EditableText), 'تطبيقي');
      await tester.tap(find.textContaining('التالي'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() async {
        final b = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('shot')),
        );
        final img = await b.toImage(pixelRatio: 1);
        final d = await img.toByteData(format: ImageByteFormat.png);
        await File('/tmp/shots/wizard_${t.id}.png')
            .writeAsBytes(d!.buffer.asUint8List());
      });
    });
  }
}
