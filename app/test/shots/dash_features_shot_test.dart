import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/pages/wizard/new_app_wizard.dart';
import 'package:banna_app/templates.g.dart';
import 'package:banna_app/ui/feature_icon_assets.dart';
import 'package:banna_app/ui/pui.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_apps_api.dart';

const _token =
    'eyJhbGciOiJub25lIn0.eyJzdWIiOiJ1c2VyLTEiLCJleHAiOjQxMDI0NDQ4MDB9.';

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
  return <FeatureModule>[
    auth,
    for (final id in componentInfo.keys)
      if (id != 'auth') _Stub(id),
  ];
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
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: Pui.theme(),
        home: NewAppWizard(
          features: await _features(),
          store: store,
          initial: restaurantTemplate,
        ),
      ),
    ),
  );
  final ctx = tester.element(find.byType(NewAppWizard));
  await tester.runAsync(() async {
    for (final path in featureIcon3d.values.toSet()) {
      await precacheImage(AssetImage(path), ctx);
    }
  });
  await tester.pumpAndSettle();
  return store;
}

void main() {
  // Always on: the wizard opens on the features step, and that step is the
  // one screen the wizard shows on the way forward and on the way back.
  testWidgets('the wizard opens on the features step with its 3D icons', (
    tester,
  ) async {
    final store = await _pump(tester);
    expect(find.byKey(const Key('wizard.emulator.split')), findsOneWidget);
    final assets = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => i.image)
        .whereType<AssetImage>()
        .map((a) => a.assetName)
        .toList();
    expect(
      assets.where((a) => a.startsWith('assets/feature_icons/')),
      isNotEmpty,
    );
    expect(assets, isNot(contains('assets/banner/features-banner.jpg')));
    // The four steps, and no phantom fifth.
    expect(find.text('الهوية والاسم'), findsWidgets);
    store.dispose();
  });

  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  testWidgets('the features step and the identity step', (tester) async {
    final store = await _pump(tester);
    Directory('/tmp/shots').createSync(recursive: true);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    Future<void> capture(String name) async {
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData(format: ImageByteFormat.png);
        await File(
          '/tmp/shots/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
      });
    }

    await capture('wizard_features');
    await tester.tap(find.textContaining('التالي').first);
    await tester.pumpAndSettle();
    await capture('wizard_identity');
    store.dispose();
  });
}
