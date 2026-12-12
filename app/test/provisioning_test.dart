import 'package:app_core/app_core.dart' show ApiException;
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// The create contract: the POST answers at once and the server seeds the
/// app's content behind it. These tests pin what the dashboard must do with
/// that, because getting it wrong is what made the same app appear twice on
/// the owner's account.
void main() {
  ServerApp parse(Map<String, dynamic> j) => ServerApp.fromJson({
    'id': 'a-12345678',
    'name': 'متجري',
    'template': 'store',
    'features': const <String>[],
    'settings': const <String, dynamic>{},
    'createdAt': '2026-12-11T20:00:00Z',
    ...j,
  });

  group('the server word for an app', () {
    test('absent means ready, so an older backend still works', () {
      expect(parse(const {}).provisioning, AppProvisioning.ready);
    });

    test('PROVISIONING is progress, not an error', () {
      expect(
        parse(const {'provisioning': 'PROVISIONING'}).provisioning,
        AppProvisioning.provisioning,
      );
    });

    test('READY is usable', () {
      expect(
        parse(const {'provisioning': 'READY'}).provisioning,
        AppProvisioning.ready,
      );
    });

    test('FAILED carries the reason the server gave', () {
      final app = parse(const {
        'provisioning': 'FAILED',
        'provisioningReason': 'seed template failed',
      });
      expect(app.provisioning, AppProvisioning.failed);
      expect(app.provisioningReason, 'seed template failed');
    });
  });

  test('create waits until the app reads READY', () async {
    final api = MemoryAppsApi()
      ..nextCreateProvisions = const [
        AppProvisioning.provisioning,
        AppProvisioning.provisioning,
        AppProvisioning.ready,
      ];
    final store = AppsStore.memory(api: api)..createPollEvery = Duration.zero;
    store.bindUser('u1');
    final phases = <String>[];

    final app = await store.create(
      name: 'متجري',
      template: AppTemplate.byId('store'),
      components: const ['auth'],
      onPhase: phases.add,
    );

    expect(app.name, 'متجري');
    expect(api.fetchOneCalls, greaterThanOrEqualTo(2));
    expect(api.createCalls, 1);
    expect(phases, contains('بنجهّز محتوى التطبيق'));
    expect(store.byId(app.id), isNotNull);
  });

  test('a create that answers PROVISIONING never returns the form early', () async {
    final api = MemoryAppsApi()
      ..nextCreateProvisions = const [
        AppProvisioning.provisioning,
        AppProvisioning.ready,
      ];
    final store = AppsStore.memory(api: api)..createPollEvery = Duration.zero;
    store.bindUser('u1');

    // The store's future is what the wizard awaits: it must not complete while
    // the server is still seeding, or the wizard would open a half-built app.
    var done = false;
    final pending = store
        .create(
          name: 'متجري',
          template: AppTemplate.byId('store'),
          components: const ['auth'],
        )
        .then((a) {
          done = true;
          return a;
        });
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);
    await pending;
    expect(done, isTrue);
  });

  test('seeding that fails says why instead of going quiet', () async {
    final api = MemoryAppsApi()
      ..provisioningReason = 'seed template failed'
      ..nextCreateProvisions = const [
        AppProvisioning.provisioning,
        AppProvisioning.failed,
      ];
    final store = AppsStore.memory(api: api)..createPollEvery = Duration.zero;
    store.bindUser('u1');

    await expectLater(
      store.create(
        name: 'متجري',
        template: AppTemplate.byId('store'),
        components: const ['auth'],
      ),
      throwsA(
        isA<AppsFailure>().having(
          (e) => e.message,
          'message',
          contains('seed template failed'),
        ),
      ),
    );
  });

  test('a lost answer is adopted on retry, not created again', () async {
    final api = MemoryAppsApi()
      ..nextCreateProvisions = const [
        AppProvisioning.provisioning,
        AppProvisioning.ready,
      ]
      ..loseCreateAnswer = true;
    final store = AppsStore.memory(api: api)..createPollEvery = Duration.zero;
    store.bindUser('u1');

    await expectLater(
      store.create(
        name: 'متجري',
        template: AppTemplate.byId('store'),
        components: const ['auth'],
      ),
      throwsA(isA<AppsFailure>()),
    );
    expect(api.createCalls, 1);

    final app = await store.create(
      name: 'متجري',
      template: AppTemplate.byId('store'),
      components: const ['auth'],
    );

    // One app on the server, not two.
    expect(api.createCalls, 1);
    expect((await api.list('u1')).length, 1);
    expect(app.name, 'متجري');
  });

  test('a wait that times out keeps the app and the retry resumes it', () async {
    final api = MemoryAppsApi()
      ..nextCreateProvisions = const [
        AppProvisioning.provisioning,
        AppProvisioning.provisioning,
        AppProvisioning.provisioning,
        AppProvisioning.ready,
      ];
    final store = AppsStore.memory(api: api)
      ..createPollEvery = Duration.zero
      ..createLimit = Duration.zero;
    store.bindUser('u1');

    await expectLater(
      store.create(
        name: 'متجري',
        template: AppTemplate.byId('store'),
        components: const ['auth'],
      ),
      throwsA(
        isA<AppsFailure>().having(
          (e) => e.message,
          'message',
          contains('من غير ما نعمل تطبيق جديد'),
        ),
      ),
    );
    // The app is on the account even though the wait ended.
    expect(store.apps.length, 1);
    expect(api.createCalls, 1);

    store.createLimit = const Duration(minutes: 5);
    final app = await store.create(
      name: 'متجري',
      template: AppTemplate.byId('store'),
      components: const ['auth'],
    );

    expect(api.createCalls, 1, reason: 'the retry must not create again');
    expect(app.id, store.apps.single.id);
  });

  test('a retry when the list cannot be read refuses to create blind', () async {
    final api = MemoryAppsApi()..loseCreateAnswer = true;
    final store = AppsStore.memory(api: api)..createPollEvery = Duration.zero;
    store.bindUser('u1');

    await expectLater(
      store.create(
        name: 'متجري',
        template: AppTemplate.byId('store'),
        components: const ['auth'],
      ),
      throwsA(isA<AppsFailure>()),
    );

    api.failNext['list'] = const ApiException('تعذّر الاتصال بالسيرفر');
    await expectLater(
      store.create(
        name: 'متجري',
        template: AppTemplate.byId('store'),
        components: const ['auth'],
      ),
      throwsA(
        isA<AppsFailure>().having(
          (e) => e.message,
          'message',
          contains('مش هنعمل تطبيق تاني قبل ما نتأكد'),
        ),
      ),
    );
    expect(api.createCalls, 1);
  });
}
