// ignore_for_file: avoid_relative_lib_imports
/// A template and the features composed for it must agree: a restaurant build
/// with store features (or the other way round) is an error, never a silent
/// app of the wrong kind. Checked by compose (build time) and by the generated
/// app itself (run time).
library;

import 'dart:convert';
import 'dart:io';

import 'package:banna_app/host/generated_config.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');
  List<String> ids(String s) =>
      resolveFeatures(parseFeatureList(s), deps, factories);

  group('compose templateMismatch', () {
    test('a restaurant build of restaurant features is fine', () {
      expect(
        templateMismatch(ids('catalog,cart,orders'), 'restaurant', deps),
        isNull,
      );
    });

    test('a store build of store features is fine', () {
      expect(
        templateMismatch(ids('store_catalog,store_cart'), 'store', deps),
        isNull,
      );
    });

    test('restaurant template with store features is an error naming both', () {
      final e = templateMismatch(
        ids('store_catalog,store_cart'),
        'restaurant',
        deps,
      );
      expect(e, isNotNull);
      expect(e, contains('restaurant'));
      expect(e, contains('store_catalog'));
    });

    test('store template with restaurant features is an error', () {
      expect(
        templateMismatch(ids('catalog,cart'), 'store', deps),
        contains('catalog'),
      );
    });

    test('mixing both kinds is an error whatever the template', () {
      final mixed = ids('catalog,store_catalog');
      expect(templateMismatch(mixed, 'restaurant', deps), isNotNull);
      expect(templateMismatch(mixed, 'store', deps), isNotNull);
    });

    test('an unknown template is an error, not a pass', () {
      expect(
        templateMismatch(ids('catalog'), 'nope', deps),
        contains('"nope"'),
      );
    });
  });

  group('compose CLI --template', () {
    Future<ProcessResult> run(String features, String template) {
      final tmp = Directory.systemTemp.createTempSync('cons');
      addTearDown(() => tmp.deleteSync(recursive: true));
      return Process.run('dart', [
        'run',
        'tools/compose.dart',
        '--features',
        features,
        '--template',
        template,
        '--print',
      ], workingDirectory: '..');
    }

    test('exits 2 with the reason on a mismatch', () async {
      final r = await run('store_catalog', 'restaurant');
      expect(r.exitCode, 2);
      expect('${r.stderr}', contains('store_catalog'));
    });

    test('exits 0 when they agree', () async {
      final r = await run('catalog,cart', 'restaurant');
      expect(r.exitCode, 0, reason: '${r.stderr}');
    });
  });

  group('generated app run time check', () {
    test('an open template takes any group at run time too', () {
      const mixed = ['auth', 'store_catalog', 'store_cart', 'booking_flow'];
      expect(
        GeneratedConfig.consistencyErrorFor(template: 'blank', composed: mixed),
        isNull,
      );
      // The build-time gate agrees, so a composed build always boots.
      expect(templateMismatch(mixed, 'blank', deps), isNull);
    });

    test('a closed template still refuses another group at run time', () {
      expect(
        GeneratedConfig.consistencyErrorFor(
          template: 'store',
          composed: const ['auth', 'store_catalog', 'booking_flow'],
        ),
        isNotNull,
      );
      expect(
        templateMismatch(
          const ['auth', 'store_catalog', 'booking_flow'],
          'store',
          deps,
        ),
        isNotNull,
      );
    });

    test('agreeing ids pass', () {
      expect(
        GeneratedConfig.consistencyErrorFor(
          template: 'restaurant',
          composed: const ['auth', 'profile', 'catalog', 'cart'],
        ),
        isNull,
      );
    });

    test('store ids in a restaurant build stop the app', () {
      final e = GeneratedConfig.consistencyErrorFor(
        template: 'restaurant',
        composed: const ['auth', 'profile', 'store_catalog'],
      );
      expect(e, contains('store_catalog'));
      expect(e, contains('restaurant'));
    });

    test('errorFor reports it with the app id and template checks', () {
      expect(
        GeneratedConfig.errorFor(
          appId: 'abc',
          template: 'store',
          composed: const ['auth', 'catalog'],
        ),
        contains('catalog'),
      );
      expect(
        GeneratedConfig.errorFor(
          appId: 'abc',
          template: 'store',
          composed: const ['auth', 'store_catalog'],
        ),
        isNull,
      );
    });
  });

  test('main_generated checks the composed ids against the template', () {
    final t = File('lib/main_generated.dart').readAsStringSync();
    expect(t, contains('composedFeatureIds'));
  });
}
