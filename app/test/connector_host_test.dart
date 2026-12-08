import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/connector.dart';
import 'package:banna_app/connectors/connector_host.dart';
import 'package:banna_app/connectors/connectors.g.dart';
import 'package:banna_app/connectors/store_connector.dart';
import 'package:banna_app/connectors/store_checkout_connector.dart';
import 'package:flutter_test/flutter_test.dart';

/// P2-E step 4: hosts run connectors from a list built from the data table.
/// They never name a connector class.
class _Cafe extends Connector {
  _Cafe(this.log);
  final List<String> log;

  @override
  String get id => 'cafe';
  @override
  Set<String> get requires => const {'cafe_menu'};
  @override
  void mount() => log.add('mount');
  @override
  void loadFor(String uid) => log.add('load $uid');
  @override
  String? get entryFeatureId => 'cafe_menu';
  @override
  void ensureEntryLoaded() => log.add('entry');
}

void main() {
  test('a connector nobody wrote into a host is mounted and loaded', () {
    final log = <String>[];
    final host = ConnectorHost([_Cafe(log)]);
    host.mountAll({'auth'}); // requires not composed: not mounted
    expect(log, isEmpty);
    host.mountAll({'auth', 'cafe_menu'});
    expect(log, ['mount']);
    expect(host.loadFor('cafe', 'u1'), isTrue);
    expect(host.loadFor('nope', 'u1'), isFalse);
    expect(host.entryHooks.single.featureId, 'cafe_menu');
    host.entryHooks.single.ensure();
    host.sessionStarted('u2', {'cafe_menu'});
    expect(log, ['mount', 'load u1', 'entry', 'load u2', 'entry']);
  });

  test('the data table builds the store connector with the right wiring', () {
    final env = ConnectorEnv(
      eventBus: EventBus(),
      features: const [],
      sessionUserId: () => 'u1',
    );
    final built = buildDataConnectors(env);
    // The checkout hand-off rides the same table now, after the catalog.
    expect(built.map((c) => c.id), [
      'bookings',
      'restaurant',
      'store',
      'store_checkout',
    ]);
    final store = built.singleWhere((c) => c.id == 'store');
    expect(store, isA<StoreConnector>());
    expect(store.requires, {'store_catalog'});
    expect(store.entryFeatureId, 'store_catalog');
    final checkout = built.singleWhere((c) => c.id == 'store_checkout');
    expect(checkout, isA<StoreCheckoutConnector>());
    expect(checkout.requires, {'store_cart', 'store_payment'});
    // Nothing mounted: loading and the entry hook do not throw.
    store
      ..loadFor('u1')
      ..ensureEntryLoaded();
  });

  test('docs/feature-factories.json says what connectors.g.dart builds', () {
    final table =
        (jsonDecode(File('../docs/feature-factories.json').readAsStringSync())
                as Map<String, dynamic>)['connectors']
            as Map<String, dynamic>;
    final data = [
      for (final e in table.entries)
        if ((e.value as Map<String, dynamic>)['host'] != true) e.key,
    ];
    final env = ConnectorEnv(
      eventBus: EventBus(),
      features: const [],
      sessionUserId: () => null,
    );
    expect(buildDataConnectors(env).map((c) => c.id), data);
    for (final id in data) {
      final c = table[id] as Map<String, dynamic>;
      final built = buildDataConnectors(env).firstWhere((b) => b.id == id);
      expect(
        built.requires,
        (c['requires'] as List<dynamic>).toSet(),
        reason: id,
      );
      expect(built.runtimeType.toString(), c['class'], reason: id);
    }
  });
}
