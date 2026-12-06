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

/// Renders the wizard's colors step and the review that follows it.
/// Run with `SHOTS=1 flutter test test/shots/theme_step_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(() async {
    await loadShotFonts();
    final bytes = await File('assets/fonts/Cairo.ttf').readAsBytes();
    final loader = FontLoader('Cairo')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  Future<void> capture(WidgetTester tester, String path) async {
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(path).writeAsBytes(data!.buffer.asUint8List());
    });
  }

  Future<void> open(WidgetTester tester, String name) async {
    Directory('/tmp/shots').createSync(recursive: true);
    tester.view.physicalSize = const Size(390, 1750);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: NewAppWizard(
            features: [
              for (final id in AppTemplate.store.components) _Stub(id),
            ],
            store: AppsStore.memory(api: MemoryAppsApi()),
            initial: AppTemplate.store,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(EditableText), name);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.textContaining('التالي'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('التالي'));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('colors step, template default', (tester) async {
    await open(tester, 'متجر ورد');
    await capture(tester, '/tmp/shots/theme-step-default.png');
  });

  testWidgets('colors step, a ready-made dark look', (tester) async {
    await open(tester, 'متجر ورد');
    await tester.tap(find.byKey(const Key('preset_1')));
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, '/tmp/shots/theme-step-dark.png');
  });

  testWidgets('colors step, own card and background', (tester) async {
    await open(tester, 'متجر ورد');
    await tester.tap(find.byKey(const Key('theme_mode_dark')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('primary_#0D9488')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('secondary_#0EA5E9')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('card_#111827')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('background_#2457E6')));
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, '/tmp/shots/theme-step-custom.png');
  });
}
