// ignore_for_file: avoid_relative_lib_imports
/// FE-5: compose functions, the generated config's fail-fast and the
/// generated registry.
library;

import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';
import '../lib/generated/registry.g.dart';
import '../lib/host/generated_config.dart';
import '../lib/host/registry_env.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');

  group('compose', () {
    test('always composes auth and profile', () {
      final ids = resolveFeatures(const [], deps, factories);
      expect(ids, containsAll(['auth', 'profile']));
    });

    test('auto-adds what a feature requires', () {
      final ids = resolveFeatures(const ['store_cart'], deps, factories);
      expect(ids, contains('store_catalog'));
      expect(ids.indexOf('store_catalog'), lessThan(ids.indexOf('store_cart')));
    });

    test('an unknown feature fails loudly', () {
      expect(
        () => resolveFeatures(const ['nope'], deps, factories),
        throwsA(isA<ComposeException>()),
      );
    });

    test('the store connector pulls its packages into the pubspec', () {
      final pkgs = packageIds(const ['store_catalog'], factories);
      expect(pkgs.length, greaterThan(1));
      expect(
        connectorsFor(const ['store_catalog'], factories),
        contains('store'),
      );
      expect(
        connectorsFor(const ['auth', 'profile'], factories),
        isNot(contains('store')),
      );
    });

    test('registry text is deterministic', () {
      final ids = resolveFeatures(const ['store_catalog'], deps, factories);
      expect(renderRegistry(ids, factories), renderRegistry(ids, factories));
    });
  });

  group('GeneratedConfig', () {
    test('an empty app id is an error', () {
      expect(GeneratedConfig.errorFor(appId: ''), contains('BANNA_APP_ID'));
      expect(GeneratedConfig.errorFor(appId: '  '), isNotNull);
      expect(GeneratedConfig.errorFor(appId: 'abc'), isNull);
    });

    test('auth always uses the app pool', () {
      expect(GeneratedConfig.authBasePathFor('abc'), contains('app-auth/abc'));
    });
  });

  test('the generated registry builds every composed feature', () {
    final ctx = FeatureContext(
      eventBus: EventBus(),
      storage: InMemoryKeyValueStore(),
    );
    final features = buildRegistry(
      RegistryEnv(
        context: ctx,
        apiClient: null,
        authConfig: const AuthConfig(socialLogin: false),
        authBasePath: GeneratedConfig.authBasePathFor('abc'),
        themeModeConfig: const ThemeModeConfig(),
      ),
    );
    expect({for (final f in features) f.id}.length, composedFeatureIds.length);
  });
}
