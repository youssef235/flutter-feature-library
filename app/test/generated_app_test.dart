// ignore_for_file: avoid_relative_lib_imports
/// FE-5: compose functions, the generated config's fail-fast and the
/// generated registry.
library;

import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';
import '../lib/generated/registry.g.dart';
import '../lib/host/generated_app.dart';
import '../lib/host/generated_config.dart';
import '../lib/host/registry_env.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('mixed builds', () {
    // Mixing two templates' features is opt-in; this is the guard that keeps
    // it honest. A spread map silently let the last feature win, so a route
    // registered by both templates sent the user to whichever loaded last.
    test('two features on the same route stop the build, naming both', () {
      final a = _RouteFeature('store_catalog', {'/store': (_) => const SizedBox()});
      final b = _RouteFeature('booking_flow', {'/store': (_) => const SizedBox()});
      expect(
        () => mergeFeatureRoutes([a, b]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(contains('/store'), contains('store_catalog'), contains('booking_flow')),
          ),
        ),
      );
    });

    test('different routes from two templates merge into one table', () {
      final a = _RouteFeature('store_catalog', {'/store': (_) => const SizedBox()});
      final b = _RouteFeature('booking_flow', {'/booking-home': (_) => const SizedBox()});
      expect(mergeFeatureRoutes([a, b]).keys, ['/store', '/booking-home']);
    });
  });

  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');

  group('compose', () {
    // Owner decision 4:41: the profile is optional. Auth is always composed;
    // the profile only when selected (and selecting it brings auth).
    test('always composes auth, and the profile only when selected', () {
      expect(resolveFeatures(const [], deps, factories), ['auth']);
      final withProfile = resolveFeatures(const ['profile'], deps, factories);
      expect(withProfile, containsAll(['auth', 'profile']));
      expect(
        resolveFeatures(const ['store_catalog'], deps, factories),
        isNot(contains('profile')),
      );
    });

    test('without the profile no profile package or code is pulled in', () {
      final ids = resolveFeatures(const ['store_catalog'], deps, factories);
      expect(packageIds(ids, factories), isNot(contains('profile')));
      expect(
        renderRegistry(ids, factories),
        isNot(contains('feature_profile')),
      );
      final choice = renderCoreChoice(ids);
      expect(choice, contains('PlainCoreConnector'));
      expect(choice, isNot(contains('core_connector.dart')));
      expect(choice, contains('coreHasProfile = false'));
      final bookings = resolveFeatures(
        const ['booking_catalog'],
        deps,
        factories,
      );
      expect(packageIds(bookings, factories), isNot(contains('profile')));
    });

    test('the core connector wires only the composed features', () {
      // Profile alone: its wiring and nothing of settings or theme_mode.
      final ids = resolveFeatures(
        const ['store_catalog', 'profile'],
        deps,
        factories,
      );
      expect(packageIds(ids, factories), contains('profile'));
      final choice = renderCoreChoice(ids);
      expect(choice, contains("import 'profile_wiring.dart'"));
      expect(choice, isNot(contains('settings')));
      expect(choice, isNot(contains('theme_mode')));
      expect(choice, contains('coreHasProfile = true'));
      // Settings and theme_mode alone, without the profile.
      final looks = resolveFeatures(
        const ['store_catalog', 'settings', 'theme_mode'],
        deps,
        factories,
      );
      final c2 = renderCoreChoice(looks);
      expect(c2, contains('SettingsWiring, ThemeModeWiring'));
      expect(c2, isNot(contains('ProfileWiring')));
      // The full set is the committed default (platform build): CoreConnector.
      final all = resolveFeatures(
        const ['store_catalog', 'profile', 'settings', 'theme_mode'],
        deps,
        factories,
      );
      expect(
        File('lib/connectors/core_choice.g.dart').readAsStringSync(),
        renderCoreChoice(all),
      );
    });

    test(
      'settings, notifications and theme_mode are packages only when picked',
      () {
        final ids = resolveFeatures(
          const ['store_catalog', 'profile'],
          deps,
          factories,
        );
        final pk = packageIds(ids, factories);
        for (final f in ['settings', 'notifications', 'theme_mode']) {
          expect(pk, isNot(contains(f)));
        }
        final hooks = renderHostHooks(ids);
        expect(hooks, isNot(contains('feature_settings')));
        expect(hooks, isNot(contains('feature_theme_mode')));
        expect(hooks, isNot(contains('feature_notifications')));
        final picked = resolveFeatures(
          const ['store_catalog', 'settings', 'notifications', 'theme_mode'],
          deps,
          factories,
        );
        expect(
          packageIds(picked, factories),
          containsAll(['settings', 'notifications', 'theme_mode']),
        );
      },
    );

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

    test('parseFeatureList trims spaces around every id and drops empties', () {
      expect(
        parseFeatureList(' store_catalog ,\tstore_cart\n, ,store_orders,'),
        ['store_catalog', 'store_cart', 'store_orders'],
      );
      expect(parseFeatureList(''), isEmpty);
    });

    test('a typo fails with a clear message, not a silent app without it', () {
      expect(
        () =>
            resolveFeatures(parseFeatureList('store_catlog'), deps, factories),
        throwsA(
          isA<ComposeException>().having(
            (e) => e.message,
            'message',
            'unknown feature "store_catlog"',
          ),
        ),
      );
      // Case and a stray inner space are typos too, never guessed.
      for (final bad in ['Store_Catalog', 'store catalog']) {
        expect(
          () => resolveFeatures(parseFeatureList(bad), deps, factories),
          throwsA(isA<ComposeException>()),
        );
      }
    });

    test('the CLI trims, and exits 2 with the error and writes nothing on an unknown id', () async {
      final tmp = Directory.systemTemp.createTempSync('compose_cli');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final ok = await Process.run('dart', [
        'run',
        'tools/compose.dart',
        '--print',
        '--features',
        ' store_catalog , store_cart ',
      ], workingDirectory: '..');
      expect(ok.exitCode, 0, reason: '${ok.stderr}');
      expect((ok.stdout as String).trim(), 'auth,store_catalog,store_cart');

      final registry = '${tmp.path}/registry.g.dart';
      final pubspec = File('${tmp.path}/pubspec.yaml')
        ..writeAsStringSync(File('pubspec.yaml').readAsStringSync());
      final before = pubspec.readAsStringSync();
      final bad = await Process.run('dart', [
        'run',
        'tools/compose.dart',
        '--features',
        'store_catalog,store_catlog',
        '--pubspec',
        pubspec.path,
        '--registry',
        registry,
      ], workingDirectory: '..');
      expect(bad.exitCode, 2);
      expect(bad.stderr as String, contains('unknown feature "store_catlog"'));
      expect(File(registry).existsSync(), isFalse);
      expect(pubspec.readAsStringSync(), before);
    });

    test(
      'the CLI fails (exit 2, writes nothing) when FEATURES is empty or blank',
      () async {
        final tmp = Directory.systemTemp.createTempSync('compose_empty');
        addTearDown(() => tmp.deleteSync(recursive: true));
        final registry = '${tmp.path}/registry.g.dart';
        final pubspec = File('${tmp.path}/pubspec.yaml')
          ..writeAsStringSync(File('pubspec.yaml').readAsStringSync());
        final before = pubspec.readAsStringSync();
        for (final raw in ['', ' , ,']) {
          final r = await Process.run('dart', [
            'run',
            'tools/compose.dart',
            '--features',
            raw,
            '--pubspec',
            pubspec.path,
            '--registry',
            registry,
          ], workingDirectory: '..');
          expect(r.exitCode, 2, reason: 'raw="$raw"');
          expect(r.stderr as String, contains('features is empty'));
        }
        expect(File(registry).existsSync(), isFalse);
        expect(pubspec.readAsStringSync(), before);
      },
    );

    test('the store connector pulls only the packages of its parts', () {
      // Changed on purpose (package split, step 1): it used to pin that one
      // store feature brought all seven store packages.
      final pkgs = packageIds(const [
        'store_catalog',
      ], factories).where((i) => i.startsWith('store_')).toList();
      expect(pkgs, ['store_catalog']);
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

/// A feature that only carries routes, for the merge guard.
final class _RouteFeature implements FeatureModule {
  _RouteFeature(this.id, this.routes);
  @override
  final String id;
  @override
  String get title => id;
  @override
  final Map<String, WidgetBuilder> routes;
  @override
  String get initialRoute => routes.keys.first;
  @override
  void init(FeatureContext context) {}
}
