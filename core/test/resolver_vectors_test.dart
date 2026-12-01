import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:app_core/src/resolver/resolver.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<Map<String, dynamic>> _realManifests() {
  final dirs = Directory('../features').listSync().whereType<Directory>();
  return [
    for (final d in dirs)
      if (File('${d.path}/feature.manifest.json').existsSync())
        _json('${d.path}/feature.manifest.json'),
  ];
}

void main() {
  const vectorsPath = '../docs/contracts/resolver-vectors.json';
  final file = _json(vectorsPath);
  final vectors = (file['vectors'] as List).cast<Map<String, dynamic>>();
  final real = _realManifests();

  test('the vector file is the frozen contract', () {
    expect(file['schema_version'], 1);
    expect(file['blueprint_schema_version'], 1);
    expect(file['error_codes'], resolverErrorCodes);
    expect(vectors.length, greaterThanOrEqualTo(55));
  });

  group('vectors', () {
    for (final v in vectors) {
      test('${v['id']} (rule ${v['rule']})', () {
        final catalog = v['group'] == 'real-catalog'
            ? real
            : (v['catalog'] as List).cast<Map<String, dynamic>>();
        final resolver = Resolver(catalog);
        final expected = v['expect'];
        for (var run = 0; run < (v['runs'] as int); run++) {
          // Decode again each run: the resolver must not depend on input
          // identity or mutate it.
          final input = jsonDecode(jsonEncode(v['input']));
          final got = jsonDecode(jsonEncode(resolver.resolve(input).toJson()));
          expect(got, expected, reason: 'run ${run + 1}');
        }
      });
    }
  });

  test('every vector runs: count is logged', () {
    // ignore: avoid_print
    print('resolver vectors executed: ${vectors.length}');
  });

  group('properties', () {
    final seed =
        int.tryParse(Platform.environment['RESOLVER_SEED'] ?? '') ?? 20261129;
    const iterations = 400;
    // ignore: avoid_print
    print('resolver property tests: seed=$seed iterations=$iterations');

    // A random catalog of 8 features; ids f0..f7.
    Map<String, dynamic> randomCase(Random rng) {
      final ids = [for (var i = 0; i < 8; i++) 'f$i'];
      final catalog = <Map<String, dynamic>>[
        for (final id in ids)
          {
            'id': id,
            'requires': [
              for (final o in ids)
                if (rng.nextInt(10) == 0)
                  {'id': o, 'kind': 'feature', 'autoAdd': rng.nextBool()},
              if (rng.nextInt(8) == 0)
                {
                  'id': 'cap${rng.nextInt(2)}',
                  'kind': 'capability',
                  'autoAdd': rng.nextBool(),
                },
            ],
            'conflicts': [
              for (final o in ids)
                if (o != id && rng.nextInt(25) == 0)
                  {'id': o, 'kind': 'feature'},
            ],
            'provides': [if (rng.nextInt(4) == 0) 'cap${rng.nextInt(2)}'],
            'settings': {
              if (rng.nextBool())
                'mode': {
                  'options': ['a', 'b'],
                  'default': 'a',
                },
            },
          },
      ];
      final picked = [
        for (final id in ids)
          if (rng.nextInt(3) == 0) id,
      ];
      final choices = {
        for (final c in ['cap0', 'cap1'])
          if (rng.nextInt(3) == 0) c: ids[rng.nextInt(8)],
      };
      return {
        'catalog': catalog,
        'picked': picked,
        'choices': choices,
        'shuffle': rng.nextInt(1 << 30),
      };
    }

    Map<String, Object?> bp(List<String> ids, Map<String, String> choices) => {
      'schema_version': 1,
      'features': [
        for (final id in ids) {'id': id, 'settings': <String, Object?>{}},
      ],
      'capabilityChoices': choices,
      'targets': <String>[],
      'template': null,
    };

    test('invariants over $iterations random catalogs and blueprints', () {
      final rng = Random(seed);
      var oks = 0;
      for (var n = 0; n < iterations; n++) {
        final c = randomCase(rng);
        final r = Resolver((c['catalog'] as List).cast<Map<String, dynamic>>());
        final picked = (c['picked'] as List).cast<String>();
        final choices = Map<String, String>.from(c['choices'] as Map);
        final tag = 'seed=$seed case=$n';
        final a = r.resolve(bp(picked, choices));
        // Deterministic: same input twice, and any input order.
        expect(
          r.resolve(bp(picked, choices)).toJson(),
          a.toJson(),
          reason: tag,
        );
        final shuffled = [...picked]..shuffle(Random(c['shuffle'] as int));
        expect(
          r.resolve(bp(shuffled, choices)).toJson(),
          a.toJson(),
          reason: '$tag shuffled',
        );
        // Sorted output, closed error codes, ok iff no errors.
        final ids = [for (final f in a.features) f.id];
        expect(ids, [...ids]..sort(), reason: tag);
        for (final e in a.errors) {
          expect(resolverErrorCodes, contains(e.code), reason: tag);
        }
        final keys = [
          for (final e in a.errors) '${e.code}|${e.feature}|${e.ref}',
        ];
        expect(keys, [...keys]..sort(), reason: tag);
        if (!a.ok) {
          expect(a.features, isEmpty, reason: tag);
          continue;
        }
        oks++;
        // Everything chosen is in, with reason "chosen".
        for (final id in picked) {
          expect(ids, contains(id), reason: tag);
          expect(a.features.firstWhere((f) => f.id == id).reason, 'chosen');
        }
        // Resolving the output again changes nothing (closed under rules).
        final again = r.resolve(bp(ids, choices));
        expect([for (final f in again.features) f.id], ids, reason: tag);
        expect(again.added, isEmpty, reason: tag);
        // Every added feature has an explaining reason.
        for (final f in a.added) {
          expect(f.reason, matches(RegExp(r'^(required_by|capability):.+$')));
        }
      }
      // The generator must produce both outcomes or it proves nothing.
      expect(oks, greaterThan(iterations ~/ 10));
      expect(oks, lessThan(iterations));
      // ignore: avoid_print
      print('property cases ok=$oks failing=${iterations - oks}');
    });

    test('the resolver never reads the template', () {
      final r = Resolver(real);
      final base = bp(['store_orders'], {});
      final a = r.resolve({...base, 'template': null}).toJson();
      for (final t in [
        {'id': 'store', 'version': '1'},
        {'id': 'zzz', 'version': '9'},
      ]) {
        expect(r.resolve({...base, 'template': t}).toJson(), a);
      }
    });
  });
}
