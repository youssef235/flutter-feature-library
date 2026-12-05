import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/design/theme/design_theme.dart';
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

/// Renders the build choice with iOS selected, and a finished iOS build.
/// Run with `SHOTS=1 flutter test test/shots/build_target_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(() async {
    await loadShotFonts();
    // These screens use Pui, whose font is Cairo; the shared loader only
    // brings the Arabic body font.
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

  Future<(AppsStore, AppProject, MemoryAppsApi)> setup(
    WidgetTester tester,
  ) async {
    Directory('/tmp/shots').createSync(recursive: true);
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api)
      ..pollEvery = const Duration(milliseconds: 5);
    store.bindUser('u1');
    final features = [for (final id in AppTemplate.core) _Stub(id)];
    final app = await store.create(
      name: 'متجر ورد',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: designTheme(),
          home: AppDetailsPage(
            features: features,
            store: store,
            appId: app.id,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    return (store, app, api);
  }

  testWidgets('build choice, android default', (tester) async {
    final (store, _, _) = await setup(tester);
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, '/tmp/shots/build-target-android.png');
    store.dispose();
  });

  testWidgets('build choice, ios selected', (tester) async {
    final (store, _, _) = await setup(tester);
    await tester.tap(find.byKey(const Key('target_ios')));
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, '/tmp/shots/build-target-ios.png');
    store.dispose();
  });

  testWidgets('a finished ios build', (tester) async {
    final (store, app, api) = await setup(tester);
    await tester.tap(find.byKey(const Key('target_ios')));
    await tester.pump(const Duration(milliseconds: 200));
    api.script['b-2'] = [BuildStatus.success];
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    for (var i = 0; i < 60 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, '/tmp/shots/build-target-ios-done.png');
    store.dispose();
  });
}
