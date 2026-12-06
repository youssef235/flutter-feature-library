/// Light and dark in a generated app: the saved theme_mode choice is applied
/// at start, and the Settings picker changes the look when theme_mode is not
/// composed. The Midnight tokens draw both, so these assert on them.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => MidnightThemeConfig.light = true);
  tearDown(MidnightThemeConfig.reset);

  testWidgets('a saved dark choice from theme_mode is applied at start', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    final storage = InMemoryKeyValueStore();
    await storage.write('theme_mode.choice', 'dark');
    final ctx = FeatureContext(eventBus: bus, storage: storage);
    final features = <FeatureModule>[
      AuthFeature()..init(ctx),
      StoreCatalogFeature()..init(ctx),
      ThemeModeFeature()..init(ctx),
    ];
    await tester.pumpWidget(
      GeneratedApp(template: 'store', eventBus: bus, features: features),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(MidnightThemeConfig.light, isFalse);
  });

  testWidgets('the Settings picker sets light and dark without theme_mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final features = <FeatureModule>[
      AuthFeature()..init(ctx),
      StoreCatalogFeature()..init(ctx),
      SettingsFeature()..init(ctx),
    ];
    await tester.pumpWidget(
      GeneratedApp(template: 'store', eventBus: bus, features: features),
    );
    await tester.pump(const Duration(milliseconds: 100));
    UserSettings pick(AppThemeMode m) => UserSettings(
      userId: 'u1',
      themeMode: m,
      language: 'ar',
      notificationsEnabled: true,
    );
    bus.emit(SettingsUpdated(pick(AppThemeMode.dark)));
    await tester.pump(const Duration(milliseconds: 50));
    expect(MidnightThemeConfig.light, isFalse);
    bus.emit(SettingsUpdated(pick(AppThemeMode.light)));
    await tester.pump(const Duration(milliseconds: 50));
    expect(MidnightThemeConfig.light, isTrue);
    // The Material theme follows the tokens: a light choice used to be handed
    // ThemeMode.dark, which put dark cards under dark text.
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    bus.emit(SettingsUpdated(pick(AppThemeMode.dark)));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('with theme_mode composed, Settings does not override it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final features = <FeatureModule>[
      AuthFeature()..init(ctx),
      StoreCatalogFeature()..init(ctx),
      SettingsFeature()..init(ctx),
      ThemeModeFeature()..init(ctx),
    ];
    await tester.pumpWidget(
      GeneratedApp(template: 'store', eventBus: bus, features: features),
    );
    await tester.pump(const Duration(milliseconds: 100));
    bus.emit(
      const SettingsUpdated(
        UserSettings(
          userId: 'u1',
          themeMode: AppThemeMode.dark,
          language: 'ar',
          notificationsEnabled: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(MidnightThemeConfig.light, isTrue);
  });
}
