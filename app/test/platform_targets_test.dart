import 'dart:convert';
import 'dart:io';

import 'package:banna_app/component_requires.dart';
import 'package:banna_app/outputs/outputs.dart';
import 'package:banna_app/platform_targets.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('the wizard checks the output target', () {
    test('android: every feature is accepted (all 30 declare it)', () {
      for (final id in featureTargets.keys) {
        expect(
          () => missingRequirements([id], target: 'android'),
          returnsNormally,
          reason: id,
        );
      }
    });

    test(
      'an output a feature does not declare is rejected with a clear message',
      () {
        Object? err;
        try {
          missingRequirements(['catalog'], target: 'ios');
        } catch (e) {
          err = e;
        }
        expect(err, isA<RequirementsUnresolved>());
        final e = err! as RequirementsUnresolved;
        expect(e.errors.map((x) => x.code), contains('TARGET_UNSUPPORTED'));
        expect(e.message, contains('غير مدعوم على المخرج'));
      },
    );

    test('no target means no output check (as before)', () {
      expect(missingRequirements(['catalog']), isEmpty);
      expect(missingRequirements(['catalog'], target: ''), isEmpty);
    });

    test('a supported output passes: web for a web feature', () {
      expect(missingRequirements(['catalog'], target: 'web'), isEmpty);
    });
  });

  group('compose --target', () {
    final deps = _json('docs/feature-dependencies.json');
    final factories = _json('docs/feature-factories.json');
    final pt =
        _json('docs/platform-targets.json')['features'] as Map<String, dynamic>;

    test('web build of web features composes', () {
      final ids = resolveFeatures(
        const ['store_catalog'],
        deps,
        factories,
        target: 'web',
        platformTargets: pt,
      );
      expect(ids, contains('store_catalog'));
    });

    test(
      'an unsupported output fails with the feature and the output named',
      () {
        expect(
          () => resolveFeatures(
            const ['store_catalog'],
            deps,
            factories,
            target: 'ios',
            platformTargets: pt,
          ),
          throwsA(
            isA<ComposeException>().having(
              (e) => e.message,
              'message',
              allOf(contains('does not support'), contains('ios')),
            ),
          ),
        );
      },
    );

    test('without --target nothing is checked', () {
      expect(
        () => resolveFeatures(const ['store_catalog'], deps, factories),
        returnsNormally,
      );
    });
  });

  group('output adapters', () {
    test('each output has its own adapter and the engine default has none', () {
      expect(outputAdapters.map((a) => a.target), ['web', 'desktop', 'ios']);
      expect(adapterFor('web'), isNotNull);
      expect(adapterFor('android'), isNull);
      expect(adapterFor('tv'), isNull);
    });

    test('the web adapter supports exactly the features that declare web', () {
      final web = adapterFor('web')!;
      expect(web.supports('catalog'), isTrue);
      expect(web.supports('nope'), isFalse);
      expect(web.unsupported(['catalog', 'nope']), ['nope']);
    });

    test('ios and desktop ship nothing until a feature is added to platform_support.json', () {
      final support = _json('docs/platform_support.json');
      final over = support['overrides'] as Map<String, dynamic>;
      for (final t in ['ios', 'desktop']) {
        final a = adapterFor(t)!;
        final declared = over.entries
            .where((e) => (e.value as List).contains(t))
            .map((e) => e.key)
            .toSet();
        final shipped = featureTargets.keys.where(a.supports).toSet();
        expect(shipped, declared, reason: t);
      }
    });

    test('the generated table has every target the schema knows', () {
      expect(outputTargets, ['android', 'ios', 'web', 'desktop']);
    });
  });

  group('display variants', () {
    const table = {
      'catalog': {'web': 'wide', 'kind:store': 'grid_first'},
      'cart': {'web': 'side_panel'},
    };

    test(
      'the app kind wins over the platform, then the platform, else null',
      () {
        String? pick(String f, String t, [String? k]) =>
            OutputAdapter.pickVariant(table, f, t, k);
        expect(pick('catalog', 'web', 'store'), 'grid_first');
        expect(pick('catalog', 'web', 'restaurant'), 'wide');
        expect(pick('catalog', 'web'), 'wide');
        expect(pick('catalog', 'ios'), isNull);
        expect(pick('catalog', 'ios', 'store'), 'grid_first');
        expect(pick('cart', 'web', 'store'), 'side_panel');
        expect(pick('nope', 'web'), isNull);
      },
    );

    test(
      'no feature declares a variant yet, so every adapter gives the default',
      () {
        for (final a in outputAdapters) {
          for (final f in featureTargets.keys) {
            expect(
              a.variantFor(f, kind: 'store'),
              isNull,
              reason: '$f ${a.target}',
            );
          }
        }
      },
    );
  });
}
