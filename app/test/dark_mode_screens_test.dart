/// Dark mode, measured on the pixels of the real composed store app.
///
/// He reported the dark theme broken on «حسابي», «المزيد» and the cart after
/// using the APK. «المزيد» is not a screen in this app (there is no such
/// label anywhere in the features), so what is left to prove is that the
/// screens that do exist draw dark when dark is chosen.
///
/// These are not goldens: a golden only says a screen did not change. Each
/// test here renders the screen, reads the pixels and asserts the mean
/// luminance is dark. A screen that keeps a white surface fails no matter what
/// the theme says.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:banna_app/generated/registry.g.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:banna_app/host/generated_config.dart';
import 'package:banna_app/host/registry_env.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter/material.dart' show Key;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goldens/golden_support.dart';

const _template = 'store';
const _boundary = ValueKey('dark-mode-boundary');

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
      authBasePath: '/app-auth/darkmode',
      themeModeConfig: const ThemeModeConfig(),
    ),
  );
  return (
    app: GeneratedApp(eventBus: bus, features: features, template: _template),
    features: features,
  );
}

/// Mean luminance of what is on screen, 0 (black) to 1 (white).
///
/// Call through [WidgetTester.runAsync]: `toImage` waits on the engine's
/// rasterizer, which fake async never advances, so awaiting it directly hangs
/// the test until the harness kills it.
Future<double> _meanLuminance(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final out = Directory('/tmp/dark-shots')..createSync(recursive: true);
  File('${out.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final bytes = data!.buffer.asUint8List();
  var total = 0.0;
  var count = 0;
  // Every 4th pixel is enough for a mean and keeps the test fast.
  for (var i = 0; i < bytes.length; i += 16) {
    total += (0.2126 * bytes[i] + 0.7152 * bytes[i + 1] + 0.0722 * bytes[i + 2]) / 255;
    count++;
  }
  final mean = total / count;
  // ignore: avoid_print
  print('LUMINANCE $name ${mean.toStringAsFixed(3)}');
  return mean;
}

/// Pumps the composed app and switches appearance the way the user's toggle
/// does: through the `theme_mode` feature, which emits [ThemeModeChanged] and
/// is what the host listens to. `MidnightThemeConfig.light` is not that switch;
/// the feature's own `defaultMode` is light, which is why a run that only set
/// the global measured a light app.
Future<void> _pumpIn(WidgetTester tester, {required bool light}) async {
  final composed = _composedApp();
  await pumpGolden(tester, RepaintBoundary(key: _boundary, child: composed.app));
  await signInGolden(tester, composed.features);
  final theme = composed.features.whereType<ThemeModeFeature>().first;
  await theme.select(light ? AppearanceMode.light : AppearanceMode.dark);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  expect(
    theme.mode.value,
    light ? AppearanceMode.light : AppearanceMode.dark,
    reason: 'the appearance switch did not take',
  );
}

Future<void> _tap(WidgetTester tester, Finder finder, String label) async {
  expect(finder, findsWidgets, reason: 'no «$label» on screen to open');
  await tester.tap(finder.first);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(loadGoldenFonts);

  group('dark mode draws dark', () {
    final screens = <String, (Finder, String)>{
      'home': (find.byType(GeneratedApp), 'الرئيسية'),
      'account': (find.text('حسابي'), 'حسابي'),
      'favorites': (find.text('المفضلة'), 'المفضلة'),
      'cart': (find.byKey(const Key('home.cart')), 'السلة'),
    };
    for (final screen in screens.entries) {
      testWidgets('store ${screen.key}', (tester) async {
        await _pumpIn(tester, light: false);
        final name = 'dark_${screen.key}';
        if (screen.key != 'home') {
          await _tap(tester, screen.value.$1, screen.value.$2);
        }
        final luminance = (await tester.runAsync(() => _meanLuminance(tester, name)))!;
        expect(
          luminance,
          lessThan(0.45),
          reason: 'store ${screen.key} in dark mode has mean luminance '
              '${luminance.toStringAsFixed(3)}: a surface is still light',
        );
      });
    }
  });

  group('light mode still draws light', () {
    // The control: if this passed with a dark luminance, the dark tests above
    // would prove nothing about the theme.
    testWidgets('store home', (tester) async {
      await _pumpIn(tester, light: true);
      final luminance = (await tester.runAsync(() => _meanLuminance(tester, 'light_home')))!;
      expect(
        luminance,
        greaterThan(0.6),
        reason: 'store home in light mode has mean luminance '
            '${luminance.toStringAsFixed(3)}: the control is not light',
      );
    });
  });
}
