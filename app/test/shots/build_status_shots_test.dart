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

/// Renders a build that is still running: how long it has been going, the
/// step the server reports, and the last line of its log. The values are the
/// ones a real build of «غالي» reported (22 minutes, frozen percent, the
/// Gradle line), so the screen is seen the way a real wait looks.
/// Run with `SHOTS=1 flutter test test/shots/build_status_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;

  setUpAll(() async {
    await loadShotFonts();
    // This page is drawn in the Atelier typography: Alexandria for headings
    // and IBM Plex Sans Arabic for text. Without both, the render is tofu.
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

  testWidgets('a running build: how long, which step, last log line', (
    tester,
  ) async {
    Directory('/tmp/shots').createSync(recursive: true);
    final api = MemoryAppsApi()
      ..runningProgress = BuildProgress.fromJson({
        'phase': 'RUNNING',
        'stepName': 'بناء ملف الـ APK',
        'stepIndex': 6,
        'stepTotal': 11,
        'stepsCompleted': 5,
        'elapsedSeconds': 1277,
        'percent': 5,
        'estimate': true,
      })
      ..buildCreatedAt = DateTime.now().subtract(const Duration(minutes: 21))
      ..buildLogText = "Running Gradle task 'assembleRelease'... 1236.5s\n";
    final store = AppsStore.memory(api: api)
      ..pollEvery = const Duration(milliseconds: 5);
    store.bindUser('u1');
    final features = [for (final id in AppTemplate.core) _Stub(id)];
    final app = await store.create(
      name: 'متجر ورد',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: designTheme(),
          home: AppDetailsPage(features: features, store: store, appId: app.id),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    api.script['b-1'] = [BuildStatus.inProgress];
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    for (var i = 0; i < 80 && !store.byId(app.id)!.building; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 200));
    await capture(tester, '/tmp/shots/build-running-log.png');
    store.dispose();
  });
}
