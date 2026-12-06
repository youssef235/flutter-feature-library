import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// The owner's Paymob keys: saved through the server, read back masked, and a
/// field left empty never erases what is saved.
void main() {
  test('saved keys come back masked with the last four only', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('u-1');
    await pumpEventQueue();

    final saved = await store.savePaymob(
      secretKey: 'sk_test_9999',
      publicKey: 'pk_test_8888',
      integrationId: '123456',
      hmacSecret: 'hmac-7777',
      mode: 'test',
    );
    expect(saved.configured, isTrue);
    expect(saved.mode, 'test');
    expect(saved.secretKeyLast4, '9999');
    expect(saved.publicKeyLast4, '8888');
    expect(saved.hmacSecretLast4, '7777');
    expect(saved.integrationId, '123456');
    // Nothing full ever comes back.
    expect(saved.toString(), isNot(contains('sk_test_9999')));
  });

  test('saving with empty fields keeps the saved keys', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('u-1');
    await pumpEventQueue();
    await store.savePaymob(secretKey: 'sk_live_4321', mode: 'live');

    final after = await store.savePaymob(mode: 'test');
    expect(after.secretKeyLast4, '4321');
    expect(after.mode, 'test');
    // The empty field went out as null, so the server keeps the stored value.
    expect(api.paymobSaves.last['secretKey'], isNull);
  });
}
