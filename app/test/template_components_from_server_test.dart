import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// The picker's rule and the save's rule were the same rule written twice, and
/// they drifted: the server keeps theme_mode, the account surface and banners
/// on every template, and the preset a new app starts with carries none of
/// them. The screen asks the server now.
void main() {
  setUp(() {
    AppTemplate.serverAcceptedComponents.clear();
    AppTemplate.serverAcceptedAsked.clear();
  });
  tearDown(() {
    AppTemplate.serverAcceptedComponents.clear();
    AppTemplate.serverAcceptedAsked.clear();
  });

  test('the server answer decides what a template offers', () async {
    final api = MemoryAppsApi()
      ..acceptedByTemplate['store'] = ['auth', 'store_catalog', 'theme_mode'];
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    await store.load();

    // Kept by the server, absent from the store preset: offered.
    expect(AppTemplate.store.allows('theme_mode'), isTrue);
    // Offered by the client's own rule, refused by the server: not offered.
    expect(AppTemplate.store.allows('banners'), isFalse);
    expect(AppTemplate.store.allows('booking_flow'), isFalse);
  });

  test('a template the server did not answer for keeps its own rule', () async {
    final api = MemoryAppsApi()
      ..acceptedByTemplate['store'] = ['auth', 'store_catalog'];
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    await store.load();

    expect(AppTemplate.serverAcceptedComponents.containsKey('restaurant'),
        isFalse);
    expect(AppTemplate.restaurant.allows('catalog'), isTrue);
    expect(AppTemplate.restaurant.allows('banners'), isTrue);
  });

  test('it asks once per template and does not ask again', () async {
    final api = MemoryAppsApi()
      ..acceptedByTemplate['store'] = ['auth', 'store_catalog'];
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    await store.load();
    final first = api.acceptedAsked.length;
    expect(first, greaterThan(0));
    await store.loadAcceptedComponents(api);
    expect(api.acceptedAsked.length, first);
  });
}
