import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/templates_page.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/dash/template_page.dart';
import 'package:banna_app/ui/pui.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_apps_api.dart';

const _token =
    'eyJhbGciOiJub25lIn0.eyJzdWIiOiJ1c2VyLTEiLCJleHAiOjQxMDI0NDQ4MDB9.';

Future<List<FeatureModule>> _features() async {
  final kv = InMemoryKeyValueStore();
  kv.write(
    AuthCubit.sessionKey,
    jsonEncode({
      'userId': 'user-1',
      'email': 'youssef@banna.app',
      'displayName': 'يوسف نادر',
      'token': _token,
    }),
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return <FeatureModule>[auth];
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

Future<AppsStore> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = AppsStore.memory(api: MemoryAppsApi());
  final features = await _features();
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: Pui.theme(),
        home: DashTemplatePage(features: features, store: store),
      ),
    ),
  );
  final ctx = tester.element(find.byType(TemplateStep));
  await tester.runAsync(() async {
    for (final id in const [
      'bookings',
      'store',
      'restaurant',
      'delivery',
      'clinic',
      'realestate',
      'education',
      'marketplace',
      'wallet',
      'crm',
      'homeservices',
      'islamic',
      'fitness',
      'travel',
    ]) {
      await precacheImage(AssetImage('assets/templates/$id.webp'), ctx);
    }
  });
  await tester.pumpAndSettle();
  return store;
}

void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  testWidgets('the live dashboard template page', (tester) async {
    final store = await _pump(tester);
    Directory('/tmp/shots').createSync(recursive: true);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      await File('/tmp/shots/dash_template.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
    });
    // One more frame with a type that is not built yet in the middle, so the
    // «قريبًا» state is on record too.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('template.next')));
      await tester.pumpAndSettle();
    }
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      await File('/tmp/shots/dash_template_soon.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
    });
    store.dispose();
  });

  testWidgets('which way a drag moves the carousel', (tester) async {
    final store = await _pump(tester);
    String counter() =>
        tester.widget<Text>(find.byKey(const Key('template.counter'))).data!;
    debugPrint('START=${counter()}');
    await tester.drag(
      find.byType(TemplateStep),
      const Offset(420, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    debugPrint('AFTER_RIGHT=${counter()}');
    await tester.drag(
      find.byType(TemplateStep),
      const Offset(-420, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    debugPrint('AFTER_LEFT=${counter()}');
    store.dispose();
  });

  testWidgets('a mouse drag turns the wheel', (tester) async {
    final store = await _pump(tester);
    String counter() =>
        tester.widget<Text>(find.byKey(const Key('template.counter'))).data!;
    final before = counter();
    await tester.drag(
      find.byType(TemplateStep),
      const Offset(-420, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(counter(), isNot(before));
    store.dispose();
  });

  testWidgets('the arrow turns the wheel too', (tester) async {
    final store = await _pump(tester);
    String counter() =>
        tester.widget<Text>(find.byKey(const Key('template.counter'))).data!;
    final before = counter();
    await tester.tap(find.byKey(const Key('template.next')));
    await tester.pumpAndSettle();
    expect(counter(), isNot(before));
    store.dispose();
  });
}
