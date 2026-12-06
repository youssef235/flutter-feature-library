import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/home_screen.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

Future<AppsStore> _store(MemoryAppsApi api) async {
  final store = AppsStore.memory(api: api)
    ..pollEvery = const Duration(milliseconds: 5);
  store.bindUser('u1');
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return store;
}

Future<(AppsStore, MemoryAppsApi, AppProject)> _openApp(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(390, 2800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = MemoryAppsApi();
  final store = AppsStore.memory(api: api)
    ..pollEvery = const Duration(milliseconds: 5);
  final features = <FeatureModule>[
    AuthFeature()..init(
      FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
    ),
  ];
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(features: features, store: store),
    ),
  );
  final auth = features.whereType<AuthFeature>().first;
  await tester.runAsync(() async {
    await auth.cubit.signIn('user@banna.app', 'password123');
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(find.text('+ تطبيق جديد'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('تطبيق فارغ'));
  await tester.pump();
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  // The name step is the last one before the review, so walk the components
  // and colors steps first and fill the name right before the review.
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('wizard.name.field')),
    'تطبيقي الجديد',
  );
  await tester.pump();
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('إنشاء التطبيق'));
  await tester.pumpAndSettle();
  return (store, api, store.apps.single);
}

void main() {
  test('a build without a platform field is an Android build', () {
    final b = AppBuild.fromJson({'buildId': 'b-1', 'status': 'SUCCESS'});
    expect(b.target, BuildTarget.android);
    final ios = AppBuild.fromJson({
      'buildId': 'b-2',
      'status': 'SUCCESS',
      'platform': 'ios',
    });
    expect(ios.target, BuildTarget.ios);
  });

  test('the store keeps the iOS target and downloads the zip', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    final app = await store.create(
      name: 'تطبيقي',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    await store.startBuild(app.id, target: BuildTarget.ios);
    expect(api.lastTarget, BuildTarget.ios);
    expect(store.byId(app.id)!.buildTarget, BuildTarget.ios);
    api.script[store.byId(app.id)!.build!.buildId] = [BuildStatus.success];
    for (var i = 0; i < 40 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(store.byId(app.id)!.buildTarget, BuildTarget.ios);
    expect(await store.downloadIos(app.id), isFalse, reason: 'no browser');
    expect(api.linksIssued, 1);
    store.dispose();
  });

  test('an Android build cannot be downloaded as an iOS file', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    final app = await store.create(
      name: 'تطبيقي',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    await store.startBuild(app.id);
    api.script[store.byId(app.id)!.build!.buildId] = [BuildStatus.success];
    for (var i = 0; i < 40 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await expectLater(
      store.downloadIos(app.id),
      throwsA(
        isA<AppsFailure>().having((e) => e.message, 'message', contains('APK')),
      ),
    );
    expect(api.linksIssued, 0);
    store.dispose();
  });

  test('a server that ignores the platform is told apart', () async {
    final api = MemoryAppsApi()..echoesTarget = false;
    final store = await _store(api);
    final app = await store.create(
      name: 'تطبيقي',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    await expectLater(
      store.startBuild(app.id, target: BuildTarget.ios),
      throwsA(
        isA<AppsFailure>().having(
          (e) => e.message,
          'message',
          contains('مش بيدعم بناء iOS'),
        ),
      ),
    );
    expect(store.byId(app.id)!.buildTarget, BuildTarget.android);
    store.dispose();
  });

  testWidgets('the iOS choice hides the APK types and warns first', (
    tester,
  ) async {
    final (store, api, _) = await _openApp(tester);
    expect(find.byKey(const Key('target_picker')), findsOneWidget);
    expect(find.byKey(const Key('abi_picker')), findsOneWidget);
    expect(find.byKey(const Key('ios_unsigned_note')), findsNothing);

    await tester.tap(find.byKey(const Key('target_ios')));
    await tester.pump();
    expect(find.byKey(const Key('abi_picker')), findsNothing);
    expect(find.byKey(const Key('ios_unsigned_note')), findsOneWidget);
    expect(
      find.textContaining('مش هيتثبّت على الآيفون'),
      findsNWidgets(2),
      reason: 'the option itself and the note above the button',
    );
    expect(find.text('ابدأ بناء iOS'), findsOneWidget);

    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastTarget, BuildTarget.ios);
    expect(api.lastAbi, ApkAbi.arm, reason: 'the APK type is not sent');
    store.dispose();
  });

  testWidgets('a finished iOS build downloads as an unsigned file', (
    tester,
  ) async {
    final (store, api, app) = await _openApp(tester);
    await tester.tap(find.byKey(const Key('target_ios')));
    await tester.pump();
    api.script['b-2'] = [BuildStatus.success];
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    for (var i = 0; i < 40 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(store.byId(app.id)!.hasSuccessfulBuild, isTrue);
    expect(find.byKey(const Key('download_ios')), findsOneWidget);
    expect(find.byKey(const Key('download_apk')), findsNothing);
    expect(find.text('تحميل ملف iOS (غير موقّع)'), findsOneWidget);
    expect(find.byKey(const Key('ios_unsigned_note')), findsOneWidget);
    store.dispose();
  });

  testWidgets('the Android build keeps its own download button', (
    tester,
  ) async {
    final (store, api, app) = await _openApp(tester);
    api.script['b-2'] = [BuildStatus.success];
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    for (var i = 0; i < 40 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.byKey(const Key('download_apk')), findsOneWidget);
    expect(find.text('تحميل APK'), findsOneWidget);
    expect(find.byKey(const Key('ios_unsigned_note')), findsNothing);
    // The source download sits on the app's own page too, not only on the
    // outputs page: one successful build, both files reachable from here.
    expect(find.byKey(const Key('download_source')), findsOneWidget);
    expect(find.text('تحميل كود المصدر'), findsOneWidget);
    store.dispose();
  });
}
