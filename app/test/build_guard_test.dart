import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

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

/// A build that is already running must never be asked for a second time, and
/// a build the server did not answer for is unknown, not absent.
void main() {
  test('a running build is not started again', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('user-1');
    await pumpEventQueue();
    final app = await store.create(
      name: 'متجر',
      template: AppTemplate.all.first,
      components: const [],
    );

    await store.startBuild(app.id);
    expect(api.artifacts.length, 1, reason: 'the first press sends one build');
    expect(store.byId(app.id)!.building, isTrue);

    // The second press is refused in the store itself, so no screen can send
    // it even if its button is somehow pressed.
    await store.startBuild(app.id);
    expect(api.artifacts.length, 1, reason: 'no second build was queued');
    store.dispose();
  });

  test('a failed read of the build is unknown, not "never built"', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('user-1');
    await pumpEventQueue();
    final app = await store.create(
      name: 'متجر',
      template: AppTemplate.all.first,
      components: const [],
    );
    expect(store.byId(app.id)!.buildUnknown, isFalse);

    api.failNext['builds'] = const ApiException('boom', statusCode: 500);
    await store.reload();
    final afterFailure = store.byId(app.id)!;
    expect(afterFailure.build, isNull);
    expect(
      afterFailure.buildUnknown,
      isTrue,
      reason: 'the read failed, so the state is not known',
    );

    // The next read succeeds: the server's own answer replaces the unknown.
    await store.reload();
    final afterRetry = store.byId(app.id)!;
    expect(afterRetry.buildUnknown, isFalse);
    expect(afterRetry.build, isNull, reason: 'this app really has no build');
    store.dispose();
  });

  testWidgets('the app page says a build is running, and offers no new one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    // The store loads and the build starts outside the test's fake clock, so
    // the page is pumped with the state already in place.
    late String appId;
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final created = await store.create(
        name: 'متجر',
        template: AppTemplate.all.first,
        components: const [],
      );
      appId = created.id;
      await store.startBuild(created.id);
    });
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashAppDetailsPage(
          store: store,
          features: features,
          appId: appId,
        ),
      ),
    );
    await tester.pump();
    expect(store.byId(appId)!.building, isTrue);
    expect(find.text('يوجد بناء جارٍ'), findsOneWidget);
    expect(find.text('ابدأ البناء'), findsNothing);
    store.dispose();
  });

  testWidgets('an unknown build state is said, not shown as «ابدأ البناء»', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    late String appId;
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final created = await store.create(
        name: 'متجر',
        template: AppTemplate.all.first,
        components: const [],
      );
      appId = created.id;
      // The page asks for the build when it opens too, so this failure has to
      // outlast the first read: the state stays unknown until the server
      // answers.
      api.failAlways['builds'] = const ApiException('boom', statusCode: 500);
      await store.reload();
    });
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashAppDetailsPage(
          store: store,
          features: features,
          appId: appId,
        ),
      ),
    );
    await tester.pump();
    expect(store.byId(appId)!.buildUnknown, isTrue);
    expect(find.text('مش قادر أجيب حالة البناء'), findsOneWidget);
    // The state row and the info row both carry the same honest word.
    expect(find.text('حالة البناء غير معروفة'), findsWidgets);
    expect(find.text('ابدأ البناء'), findsNothing);
    store.dispose();
  });

  testWidgets('a finished build shows its real state and the download', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    late String appId;
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final created = await store.create(
        name: 'متجر',
        template: AppTemplate.all.first,
        components: const [],
      );
      appId = created.id;
      await store.startBuild(created.id);
      final buildId = store.byId(appId)!.build!.buildId;
      api.script[buildId] = [BuildStatus.success];
      // The server itself now reports the build as finished.
      await api.build('user-1', appId, buildId);
      await store.reload();
    });
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashAppDetailsPage(
          store: store,
          features: features,
          appId: appId,
        ),
      ),
    );
    await tester.pump();
    expect(store.byId(appId)!.hasSuccessfulBuild, isTrue);
    expect(find.text('تحميل APK'), findsOneWidget);
    expect(find.text('يوجد بناء جارٍ'), findsNothing);
    store.dispose();
  });
}
