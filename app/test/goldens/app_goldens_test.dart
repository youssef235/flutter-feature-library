/// Baseline goldens for the app a customer actually sees.
///
/// The web work must not change the app by a single pixel, so these render
/// the real composed generated app (the same `buildRegistry` the build uses)
/// with its own fakes, at phone size, and compare byte for byte. A layout,
/// token or theme change in a feature shows up here as a diff.
///
/// Update them only on purpose: `flutter test test/goldens --update-goldens`.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/generated/registry.g.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:banna_app/host/generated_config.dart';
import 'package:banna_app/host/registry_env.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_test/flutter_test.dart';

import 'golden_support.dart';

const _template = 'store';
const _firstProduct = 'ساعة لونا كلاسيك';

/// The composed app as the build composes it: same registry, same order,
/// no backend (the registry's in-memory fakes).
({Widget app, List<FeatureModule> features}) _composedApp() {
  GeneratedConfig.composedIds = composedFeatureIds;
  final bus = EventBus();
  final context = FeatureContext(
    eventBus: bus,
    storage: InMemoryKeyValueStore(),
  );
  final features = buildRegistry(
    RegistryEnv(
      context: context,
      apiClient: null,
      authConfig: const AuthConfig(socialLogin: false),
      authBasePath: '/app-auth/golden',
      themeModeConfig: const ThemeModeConfig(),
    ),
  );
  return (
    app: GeneratedApp(eventBus: bus, features: features, template: _template),
    features: features,
  );
}

Future<void> _golden(
  WidgetTester tester,
  String name, {
  bool signedIn = true,
  Future<void> Function(WidgetTester tester)? then,
}) async {
  final composed = _composedApp();
  await pumpGolden(tester, composed.app);
  if (signedIn) {
    await signInGolden(tester, composed.features);
  }
  if (then != null) await then(tester);
  await expectLater(
    find.byType(GeneratedApp),
    matchesGoldenFile('png/$name.png'),
  );
}

void main() {
  setUpAll(loadGoldenFonts);

  testWidgets('store: sign-in wall', (tester) async {
    await _golden(tester, 'store_signin', signedIn: false);
  });

  testWidgets('store: home', (tester) async {
    await _golden(tester, 'store_home');
  });

  testWidgets('store: categories', (tester) async {
    await _golden(
      tester,
      'store_categories',
      then: (tester) async {
        await tester.tap(find.text('الأقسام').first);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      },
    );
  });

  testWidgets('store: product detail', (tester) async {
    await _golden(
      tester,
      'store_product',
      then: (tester) async {
        await tester.tap(find.text(_firstProduct).first);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      },
    );
  });

  testWidgets('store: favorites', (tester) async {
    await _golden(
      tester,
      'store_favorites',
      then: (tester) async {
        await tester.tap(find.text('المفضلة').first);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      },
    );
  });

  testWidgets('store: account', (tester) async {
    await _golden(
      tester,
      'store_account',
      then: (tester) async {
        await tester.tap(find.text('حسابي').first);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      },
    );
  });
}
