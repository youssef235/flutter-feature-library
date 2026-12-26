import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/platform_features.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

Future<(AppsStore, MemoryAppsApi, String)> _readyApp() async {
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
  return (store, api, app.id);
}

void main() {
  test(
    'the store asks a fresh link per click (no browser: returns false)',
    () async {
      final (store, api, id) = await _readyApp();
      expect(await store.downloadSource(id), isFalse);
      expect(await store.downloadSource(id), isFalse);
      expect(api.sourceLinksIssued, 2);
      expect(api.linksIssued, 0, reason: 'the APK link is a separate call');
      store.dispose();
    },
  );

  Future<String> failWith(ApiException e) async {
    final (store, api, id) = await _readyApp();
    api.failNext['downloadSource'] = e;
    try {
      await store.downloadSource(id);
    } on AppsFailure catch (f) {
      return f.message;
    } finally {
      store.dispose();
    }
    return 'NO ERROR';
  }

  test('each failure has its own clear Arabic message', () async {
    final notOwner = await failWith(const ApiException('x', statusCode: 403));
    final noSession = await failWith(const ApiException('x', statusCode: 401));
    final notReady = await failWith(
      const ApiException('x', statusCode: 409, code: 'BUILD_NOT_READY'),
    );
    expect(notOwner, contains('غير مسموح'));
    expect(noSession, contains('جلستك'));
    expect(notReady, contains('كود المصدر'));
    expect(notReady, contains('ابنِه من جديد'));
    expect({notOwner, noSession, notReady}.length, 3);
    for (final m in [notOwner, noSession, notReady]) {
      expect(RegExp(r'[\u0600-\u06FF]').hasMatch(m), isTrue);
    }
  });

  test('without a successful build nothing is requested', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final app = await store.create(
      name: 'x',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    await expectLater(
      store.downloadSource(app.id),
      throwsA(isA<AppsFailure>()),
    );
    expect(api.sourceLinksIssued, 0);
    store.dispose();
  });

  testWidgets('the source page button runs the live action, others stay demo', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(1200, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    var calls = 0;
    final source = deliveryFeatures.firstWhere((f) => f.id == 'source');
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlatformFeaturePage(
            feature: source,
            live: {
              source.actions.first: () async {
                calls++;
                return 'بدأ تنزيل كود المصدر';
              },
            },
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('platform.action.0')));
    await t.pumpAndSettle();
    expect(calls, 1);
    expect(find.textContaining('بدأ تنزيل كود المصدر'), findsOneWidget);
    expect(find.textContaining('غير موصّل'), findsNothing);
    // The APK page has no live action: it still says it is not connected.
    final apk = deliveryFeatures.firstWhere((f) => f.id == 'apk');
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PlatformFeaturePage(feature: apk)),
      ),
    );
    await t.tap(find.byKey(const Key('platform.action.0')));
    await t.pumpAndSettle();
    expect(find.textContaining('غير موصّل'), findsOneWidget);
  });
}
