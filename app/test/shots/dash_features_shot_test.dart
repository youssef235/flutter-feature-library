import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/templates.g.dart';
import 'package:banna_app/ui/dash/features_page.dart';
import 'package:banna_app/ui/dash/shell.dart';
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
        home: DashFeaturesPage(
          features: await _features(),
          store: store,
          template: restaurantTemplate,
        ),
      ),
    ),
  );
  final ctx = tester.element(find.byType(DashShell));
  await tester.runAsync(() async {
    for (final path in featureIcon3d.values.toSet()) {
      await precacheImage(AssetImage(path), ctx);
    }
  });
  await tester.pumpAndSettle();
  return store;
}

void main() {
  // Always on: the banner is gone, and every card carries a 3D icon.
  testWidgets('the feature cards carry the 3D icons and no banner', (
    tester,
  ) async {
    final store = await _pump(tester);
    final assets = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => i.image)
        .whereType<AssetImage>()
        .map((a) => a.assetName)
        .toList();
    expect(assets, isNot(contains('assets/banner/features-banner.jpg')));
    expect(assets, contains('assets/feature_icons/takeaway-cup.png'));
    expect(assets, contains('assets/feature_icons/bag.png'));
    expect(assets, contains('assets/feature_icons/lock.png'));
    store.dispose();
  });

  testWidgets('every feature id has its own 3D icon', (tester) async {
    for (final id in componentInfo.keys) {
      expect(featureIcon3dFor(id), isNotNull, reason: id);
    }
    expect(featureIcon3d.values.every((p) => p.startsWith('assets/feature_icons/')), isTrue);
  });

  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  testWidgets('the live features page', (tester) async {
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

    await capture('dash_features');
    // The detail sheet, on the first card, so the big 3D icon is on record too.
    await tester.tap(find.text('عرض المزيد').first);
    await tester.pumpAndSettle();
    await capture('dash_features_sheet');
    store.dispose();
  });
}
