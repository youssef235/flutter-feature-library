/// P2-H H3: the template and the restaurant values of a build reach the
/// generated app; an empty or unknown template fails with a clear message.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:banna_app/host/generated_config.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/restaurant_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('template check', () {
    test('an empty template is an error that names the define', () {
      for (final t in ['', '  ']) {
        expect(
          GeneratedConfig.errorFor(appId: 'abc', template: t),
          contains('BANNA_TEMPLATE'),
        );
      }
    });

    test('an unknown template is an error that lists the known ones', () {
      final e = GeneratedConfig.errorFor(appId: 'abc', template: 'nope');
      expect(e, contains('"nope"'));
      expect(e, contains('restaurant'));
      expect(e, contains('store'));
    });

    test(
      'a known template passes; without a template argument nothing is asked',
      () {
        expect(
          GeneratedConfig.errorFor(appId: 'abc', template: 'store'),
          isNull,
        );
        expect(
          GeneratedConfig.errorFor(appId: 'abc', template: 'restaurant'),
          isNull,
        );
        expect(GeneratedConfig.errorFor(appId: 'abc'), isNull);
      },
    );

    test('the app id is still checked first', () {
      expect(
        GeneratedConfig.errorFor(appId: '', template: 'store'),
        contains('BANNA_APP_ID'),
      );
    });
  });

  group('tabs come from the preset', () {
    test('restaurant and store have their own tabs', () {
      final r = GeneratedConfig.tabsFor('restaurant').map((t) => t.route);
      final s = GeneratedConfig.tabsFor('store').map((t) => t.route);
      expect(r, isNotEmpty);
      expect(s, isNotEmpty);
      expect(r.toList(), isNot(s.toList()));
      expect(
        GeneratedConfig.tabsFor('restaurant').map((t) => t.label).toList(),
        Presets.tabs['restaurant']!.map((t) => t.label).toList(),
      );
    });

    test('an unknown or empty template throws, never falls back to store', () {
      expect(() => GeneratedConfig.tabsFor('nope'), throwsStateError);
      expect(() => GeneratedConfig.tabsFor(''), throwsStateError);
    });

    testWidgets('GeneratedApp with an unknown template does not start', (
      tester,
    ) async {
      final bus = EventBus();
      await tester.pumpWidget(
        GeneratedApp(template: 'nope', eventBus: bus, features: const []),
      );
      expect(tester.takeException(), isA<StateError>());
    });
  });

  group('restaurant values', () {
    test(
      'a restaurant build names no restaurant by default (the token decides)',
      () {
        expect(
          RestaurantDefaults.idFor(template: 'restaurant', env: ''),
          isEmpty,
        );
      },
    );

    test('a build define wins, and a store build has no restaurant', () {
      expect(RestaurantDefaults.idFor(template: 'store', env: 'r9'), 'r9');
      expect(RestaurantDefaults.idFor(template: 'store', env: ''), isEmpty);
    });
  });

  test('main_generated passes the build values to the app', () {
    final t = File('lib/main_generated.dart').readAsStringSync();
    for (final needle in [
      'template: GeneratedConfig.template',
      'restaurantId: GeneratedConfig.restaurantId',
      'restaurantName: GeneratedConfig.restaurantName',
    ]) {
      expect(t, contains(needle));
    }
  });
}
