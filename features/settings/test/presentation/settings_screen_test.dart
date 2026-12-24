import 'package:app_core/app_core.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Screen-level proof that the mounted [SettingsConfig] shapes the
/// settings UI, per rule 9 (typed options at mount time).
void main() {
  // The owner picks Arabic or English for his app. The screen used to answer
  // in Arabic whatever the setting said, so the language choice changed
  // nothing the customer could see.
  testWidgets('the screen follows the app language, not a fixed Arabic', (
    tester,
  ) async {
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    expect(SettingsStrings.forAppLanguage.title, 'Settings');
    AppMoney.apply(languageCode: 'ar');
    expect(SettingsStrings.forAppLanguage.title, 'الإعدادات');
  });

  Future<SettingsFeature> pumpScreen(
    WidgetTester tester,
    SettingsConfig config,
  ) async {
    final feature =
        SettingsFeature(
          config: config,
          strings: SettingsStrings.en,
          repository: FakeSettingsRepository(latency: Duration.zero),
        )..init(
          FeatureContext(
            eventBus: EventBus(),
            storage: InMemoryKeyValueStore(),
          ),
        );
    final builder = feature.routes[SettingsFeature.settingsRoute]!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(builder: builder),
      ),
    );
    await feature.loadFor('u-1');
    await tester.pumpAndSettle();
    return feature;
  }

  testWidgets('default config shows appearance, language and notifications', (
    tester,
  ) async {
    await pumpScreen(tester, const SettingsConfig());

    expect(find.byKey(const Key('settings.theme')), findsOneWidget);
    expect(find.byKey(const Key('settings.language')), findsOneWidget);
    expect(find.byKey(const Key('settings.notifications')), findsOneWidget);
  });

  testWidgets('the back control says رجوع in Arabic, not Back', (tester) async {
    final feature = SettingsFeature(
      config: const SettingsConfig(),
      strings: SettingsStrings.ar,
      repository: FakeSettingsRepository(latency: Duration.zero),
    )..init(
      FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
    );
    final builder = feature.routes[SettingsFeature.settingsRoute]!;
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: Builder(builder: builder)),
    );
    await feature.loadFor('u-1');
    await tester.pumpAndSettle();

    expect(find.byTooltip('رجوع'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('en_only hides the language section', (tester) async {
    await pumpScreen(
      tester,
      const SettingsConfig(languages: LanguageOptions.enOnly),
    );

    expect(find.byKey(const Key('settings.language')), findsNothing);
    expect(find.byKey(const Key('settings.theme')), findsOneWidget);
  });

  testWidgets('disabled toggles hide their sections', (tester) async {
    await pumpScreen(
      tester,
      const SettingsConfig(themePicker: false, notificationsToggle: false),
    );

    expect(find.byKey(const Key('settings.theme')), findsNothing);
    expect(find.byKey(const Key('settings.notifications')), findsNothing);
    expect(find.byKey(const Key('settings.language')), findsOneWidget);
  });

  testWidgets('tapping dark mode persists through the cubit', (tester) async {
    final feature = await pumpScreen(tester, const SettingsConfig());

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(feature.cubit.state.settings!.themeMode, AppThemeMode.dark);
  });

  testWidgets('the notifications switch persists through the cubit', (
    tester,
  ) async {
    final feature = await pumpScreen(tester, const SettingsConfig());

    await tester.tap(find.byKey(const Key('settings.notifications')));
    await tester.pumpAndSettle();

    expect(feature.cubit.state.settings!.notificationsEnabled, isFalse);
  });

  testWidgets('the default screen is Arabic and reads right to left', (
    tester,
  ) async {
    final feature =
        SettingsFeature(
          repository: FakeSettingsRepository(latency: Duration.zero),
        )..init(
          FeatureContext(
            eventBus: EventBus(),
            storage: InMemoryKeyValueStore(),
          ),
        );
    final builder = feature.routes[SettingsFeature.settingsRoute]!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(builder: builder),
      ),
    );
    await feature.loadFor('u-1');
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('داكن'), findsOneWidget);
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Dark'), findsNothing);
    final dir = Directionality.of(tester.element(find.text('المظهر')));
    expect(dir, TextDirection.rtl);
  });
}
