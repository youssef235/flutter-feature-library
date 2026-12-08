import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_apps_api.dart';

Future<AppsStore> _store(MemoryAppsApi api) async {
  final store = AppsStore.memory(api: api)
    ..pollEvery = const Duration(milliseconds: 5);
  store.bindUser('u1');
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return store;
}

Future<AppProject> _create(AppsStore s, [String name = 'تطبيقي']) => s.create(
  name: name,
  template: AppTemplate.store,
  components: AppTemplate.store.components,
);

void main() {
  test('create goes to the server and uses the server id', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    final app = await _create(store);
    expect(app.id, startsWith('srv-'));
    expect((await api.list('u1')).single.id, app.id);
    expect(app.build, isNull);
    store.dispose();
  });

  test('a failed create throws and adds nothing', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    api.failNext['create'] = ApiException('اسم التطبيق مطلوب', statusCode: 400);
    await expectLater(_create(store), throwsA(isA<AppsFailure>()));
    expect(store.apps, isEmpty);
    store.dispose();
  });

  test('build goes queued, in progress, success, then downloads', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    final app = await _create(store);
    api.script['b-2'] = [BuildStatus.inProgress, BuildStatus.success];
    await store.startBuild(app.id);
    expect(store.byId(app.id)!.buildStatus, isNotNull);
    expect(store.byId(app.id)!.hasSuccessfulBuild, isFalse);
    for (var i = 0; i < 40 && !store.byId(app.id)!.hasSuccessfulBuild; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(store.byId(app.id)!.hasSuccessfulBuild, isTrue);
    expect(store.readyCount, 1);
    expect(await store.downloadApk(app.id), isFalse, reason: 'no browser');
    expect(api.linksIssued, 1, reason: 'a fresh signed link per click');
    await store.downloadApk(app.id);
    expect(api.linksIssued, 2, reason: 'the link is never cached');
    store.dispose();
  });

  test('a failed build keeps its state and can be retried', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    final app = await _create(store);
    api.script['b-2'] = [BuildStatus.failure];
    await store.startBuild(app.id);
    for (var i = 0; i < 40 && store.byId(app.id)!.building; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(store.byId(app.id)!.buildStatus, BuildStatus.failure);
    expect(store.readyCount, 0);
    store.dispose();
  });

  test('rename, edit and delete reach the server', () async {
    final api = MemoryAppsApi();
    final store = await _store(api);
    final app = await _create(store);
    await store.rename(app.id, 'اسم جديد');
    expect((await api.list('u1')).single.name, 'اسم جديد');
    await store.remove(app.id);
    expect(await api.list('u1'), isEmpty);
    store.dispose();
  });

  test(
    'apps saved only on the device are uploaded once, then removed',
    () async {
      SharedPreferences.setMockInitialValues({
        'banna.apps.v2.u1':
            '{"apps":[{"id":"loc-1","name":"ttffft","template":"bookings",'
            '"components":["auth","booking_catalog"],"createdAt":1700000000000}]}',
      });
      final api = MemoryAppsApi();
      final store = AppsStore.persisted(api: api);
      store.bindUser('u1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final onServer = await api.list('u1');
      expect(onServer.map((a) => a.name), ['ttffft']);
      expect(onServer.single.id, startsWith('srv-'));
      expect(onServer.single.features, ['auth', 'booking_catalog']);
      expect(store.apps.single.name, 'ttffft');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('banna.apps.v2.u1'), isNull);
      // A second load does not upload it again.
      await store.reload();
      expect((await api.list('u1')).length, 1);
      store.dispose();
    },
  );

  test('a failed upload keeps the device copy for the next try', () async {
    SharedPreferences.setMockInitialValues({
      'banna.apps.v2.u1':
          '{"apps":[{"id":"loc-1","name":"ttffft","template":"bookings",'
          '"components":["auth"],"createdAt":1700000000000}]}',
    });
    final api = MemoryAppsApi();
    api.failNext['create'] = const ApiException('down', statusCode: 502);
    final store = AppsStore.persisted(api: api);
    store.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('banna.apps.v2.u1'), isNotNull);
    expect(await api.list('u1'), isEmpty);
    store.dispose();
  });

  test('two pages loading at once upload a device app only once', () async {
    SharedPreferences.setMockInitialValues({
      'banna.apps.v2.u1':
          '{"apps":[{"id":"loc-1","name":"ttffft","template":"bookings",'
          '"components":["auth"],"createdAt":1700000000000},'
          '{"id":"loc-2","name":"متجري","template":"store",'
          '"components":["auth"],"createdAt":1700000000001}]}',
    });
    final api = MemoryAppsApi();
    final a = AppsStore.persisted(api: api);
    final b = AppsStore.persisted(api: api);
    a.bindUser('u1');
    b.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect((await api.list('u1')).map((x) => x.name).toList()..sort(), [
      'ttffft',
      'متجري',
    ]);
    a.dispose();
    b.dispose();
  });

  test('backend errors show friendly Arabic, never raw English', () {
    String m(ApiException e) => friendlyApiMessage(e);
    expect(
      m(
        const ApiException(
          'Use /download-link instead',
          code: 'DOWNLOAD_MOVED',
          statusCode: 410,
        ),
      ),
      contains('حدّث الصفحة'),
    );
    expect(
      m(const ApiException('x', code: 'BUILD_NOT_READY', statusCode: 409)),
      'البناء لسه ما اكتملش.',
    );
    expect(
      m(
        const ApiException('x', code: 'BUILD_ALREADY_RUNNING', statusCode: 409),
      ),
      contains('بناء شغال'),
    );
    // The account-wide busy signal the server really sends when another app of
    // the same owner is still building.
    expect(
      m(const ApiException('x', code: 'CLOUD_BUILD_BUSY', statusCode: 409)),
      contains('بناء شغال بالفعل'),
    );
    expect(
      m(const ApiException('x', code: 'APP_NOT_FOUND', statusCode: 404)),
      contains('مش موجود'),
    );
    expect(
      m(const ApiException('Unauthorized', statusCode: 401)),
      contains('سجّل دخولك'),
    );
    expect(m(const ApiException('Boom', statusCode: 500)), contains('السيرفر'));
    expect(
      m(const ApiException('Some English text')),
      'حصل خطأ. جرّب مرة تانية.',
    );
    expect(m(const ApiException('رسالة عربية')), 'رسالة عربية');
    // A bare exception is not proof the request never arrived.
    expect(
      friendlyApiMessage(Exception('socket')),
      isNot(contains('تعذّر الاتصال')),
    );
    // The transport layer's own words are the only thing that say it.
    expect(
      friendlyApiMessage(
        const ApiException('تعذّر الاتصال بالسيرفر. جرّب مرة تانية.'),
      ),
      contains('تعذّر الاتصال'),
    );
  });
}
