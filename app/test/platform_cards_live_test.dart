import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/platform_features.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The delivery cards used to print invented numbers (a 24.6 MB file, version
/// 1.0.2) and every action opened a "demo" dialog. They now show the real
/// build and run the real actions.
Future<(AppsStore, MemoryAppsApi, AppProject)> _readyApp() async {
  final api = MemoryAppsApi();
  final store = AppsStore.memory(api: api)
    ..pollEvery = const Duration(milliseconds: 5);
  store.bindUser('u1');
  await Future<void>.delayed(const Duration(milliseconds: 20));
  final app = await store.create(
    name: 'مطعم الندى',
    template: AppTemplate.store,
    components: AppTemplate.store.components,
  );
  api.script['b-2'] = [BuildStatus.success];
  await store.startBuild(app.id);
  for (var i = 0; i < 40 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return (store, api, store.byId(app.id)!);
}

PlatformFeature _apkFeature() =>
    platformFeatures.firstWhere((f) => f.id == 'apk');

Future<void> _pumpApkCard(
  WidgetTester tester,
  AppsStore store,
  AppProject app,
) async {
  final f = _apkFeature();
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: PlatformFeaturePage(
        feature: f,
        appName: app.name,
        live: deliveryLiveActions(store, app, f),
        statsLoader: () => apkStatsFor(store, app),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('the APK card shows the real build, never an invented size', (
    tester,
  ) async {
    final ready = (await tester.runAsync(_readyApp))!;
    final (store, _, app) = ready;
    await _pumpApkCard(tester, store, app);

    // Real values from the build and from the server's download link.
    expect(find.text('معرّف البناء'), findsOneWidget);
    final build = app.build!;
    final short = build.buildId.length > 8
        ? build.buildId.substring(0, 8)
        : build.buildId;
    expect(find.text(short), findsOneWidget);
    expect(find.text('اسم الملف'), findsOneWidget);
    expect(find.text('app-${app.id}.apk'), findsOneWidget);

    // The old made-up numbers are gone.
    expect(find.textContaining('٢٤٫٦'), findsNothing);
    expect(find.textContaining('1.0.2'), findsNothing);
    expect(find.textContaining('٥٨٫٣'), findsNothing);
    expect(find.textContaining('Android 7'), findsNothing);
    store.dispose();
  });

  testWidgets('«تنزيل APK» asks the server for a real link', (tester) async {
    final ready = (await tester.runAsync(_readyApp))!;
    final (store, api, app) = ready;
    await _pumpApkCard(tester, store, app);
    // The stat row already asked for the file name once; a tap asks again.
    final before = api.linksIssued;

    await tester.tap(find.text('تنزيل APK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(api.linksIssued, before + 1, reason: 'a fresh signed link');
    expect(
      find.textContaining('التنزيل متاح من المتصفح فقط'),
      findsOneWidget,
      reason: 'a widget test has no browser, so the store reports that',
    );
    store.dispose();
  });

  testWidgets('«مشاركة رابط التنزيل» copies the real link', (tester) async {
    final ready = (await tester.runAsync(_readyApp))!;
    final (store, _, app) = ready;
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pumpApkCard(tester, store, app);

    await tester.tap(find.text('مشاركة رابط التنزيل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(copied, hasLength(1));
    expect(copied.single, startsWith('https://signed.example/'));
    expect(find.textContaining('اتنسخ رابط التنزيل'), findsOneWidget);
    store.dispose();
  });

  testWidgets('the AAB card says what is actually missing', (tester) async {
    final ready = (await tester.runAsync(_readyApp))!;
    final (store, _, app) = ready;
    final f = platformFeatures.firstWhere((x) => x.id == 'aab');
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PlatformFeaturePage(
          feature: f,
          appName: app.name,
          live: deliveryLiveActions(store, app, f),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('٣١٫٢'), findsNothing);
    expect(find.textContaining('1.0.2'), findsNothing);
    await tester.tap(find.text('تنزيل AAB'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('السيرفر لسه مش بيدّي رابط تحميل'), findsOneWidget);
    store.dispose();
  });
}
