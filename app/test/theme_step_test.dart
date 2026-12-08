import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/home_screen.dart';
import 'package:banna_app/local_runner.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// Walks the wizard up to the colors step (template, name, components).
Future<(AppsStore, AppProject?)> _toColors(
  WidgetTester tester, {
  bool create = false,
}) async {
  tester.view.physicalSize = const Size(390, 2800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = AppsStore.memory(api: MemoryAppsApi());
  final features = <FeatureModule>[
    AuthFeature()..init(
      FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
    ),
  ];
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(features: features, store: store),
    ),
  );
  final auth = features.whereType<AuthFeature>().first;
  await tester.runAsync(() async {
    await auth.cubit.signIn('user@banna.app', 'password123');
    // The store loads this owner's apps off the sign-in, on the real clock:
    // let it finish before the home can draw its button.
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
  await tester.tap(find.text('تطبيق جديد').first);
  await tester.pumpAndSettle();
  // The template page names its blank start «ابدأ من الصفر» now; keep the
  // old label as a fallback so the walk holds either way.
  final blank = find.text('ابدأ من الصفر');
  await tester.tap(
    blank.evaluate().isNotEmpty ? blank : find.text('تطبيق فارغ'),
  );
  await tester.pump();
  // The wizard asks for the components and the colors before the name.
  await tester.tap(find.textContaining('التالي'));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('التالي'));
  await tester.pumpAndSettle();
  if (!create) return (store, null);
  await _toReview(tester);
  await tester.tap(find.text('إنشاء التطبيق'));
  await tester.pumpAndSettle();
  return (store, store.apps.single);
}

/// Fills the name step (the last one before the review) and moves on. Call it
/// from the colors step; it moves to the name step itself.
Future<void> _toReview(
  WidgetTester tester, [
  String name = 'تطبيقي الجديد',
]) async {
  if (find.byKey(const Key('wizard.name.field')).evaluate().isEmpty) {
    await tester.tap(find.textContaining('التالي'));
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byKey(const Key('wizard.name.field')), name);
  await tester.pump();
  await tester.tap(find.textContaining('التالي'));
  await tester.pumpAndSettle();
}


/// The colour swatches live under «متقدم» now: the step is about the app's
/// identity first, the palette second. Open the fold before touching one.
Future<void> _openLook(WidgetTester tester) async {
  if (find.byKey(const Key('primary_default')).evaluate().isNotEmpty) return;
  final toggle = find.byKey(const Key('look_advanced_toggle'));
  if (toggle.evaluate().isEmpty) return;
  await tester.tap(toggle);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the wizard has a colors step with a live preview', (
    tester,
  ) async {
    final (store, _) = await _toColors(tester);
    expect(find.textContaining('الهوية والاسم'), findsWidgets);
    expect(find.text('شكل التطبيق'), findsOneWidget);
    expect(find.byKey(const Key('theme_preview')), findsOneWidget);
    // The mode row is gone until dark mode ships (platform_flags.dart).
    expect(find.byKey(const Key('theme_mode_light')), findsNothing);
    // Dark mode is hidden (platform_flags.dart).
    expect(find.byKey(const Key('theme_mode_dark')), findsNothing);
    // The palette is folded under «متقدم» until the owner opens it.
    expect(find.byKey(const Key('primary_default')), findsNothing);
    await _openLook(tester);
    expect(find.byKey(const Key('primary_default')), findsOneWidget);
    expect(find.byKey(const Key('primary_#7C3AED')), findsOneWidget);
    store.dispose();
  });

  testWidgets('a wide screen keeps the preview next to the controls', (
    tester,
  ) async {
    final (store, _) = await _toColors(tester);
    tester.view.physicalSize = const Size(1280, 1000);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('look_preview_card')), findsOneWidget);
    expect(find.byKey(const Key('theme_preview')), findsOneWidget);
    // Side by side: the preview starts at the top of the page, not below the
    // controls the way it does on a phone.
    final previewTop = tester
        .getTopLeft(find.byKey(const Key('look_preview_card')))
        .dy;
    final controlsTop = tester.getTopLeft(find.text('شكل التطبيق')).dy;
    expect((previewTop - controlsTop).abs(), lessThan(60));
    store.dispose();
  });

  // Dark mode is hidden (platform_flags.dart): the mode is always light and
  // the colour picks still save. Renamed from '...and dark mode...'.
  testWidgets('picking a color saves it on the app, which stays light', (
    tester,
  ) async {
    final (store, _) = await _toColors(tester);
    await _openLook(tester);
    await tester.tap(find.byKey(const Key('primary_#7C3AED')));
    await tester.pump();
    await _openLook(tester);
    await tester.tap(find.byKey(const Key('secondary_#0D9488')));
    await tester.pump();
    // The preview follows the picks before anything is saved.
    expect(find.byKey(const Key('theme_preview')), findsOneWidget);
    await _toReview(tester);
    expect(find.textContaining('غامق'), findsNothing);
    await tester.tap(find.text('إنشاء التطبيق'));
    await tester.pumpAndSettle();
    final app = store.apps.single;
    expect(app.settings['themeMode'], 'light');
    expect(app.settings['primaryColor'], '#7C3AED');
    expect(app.settings['secondaryColor'], '#0D9488');
    expect(app.settings['template'], 'blank');
    store.dispose();
  });

  testWidgets('a ready-made look fills in the colors', (tester) async {
    final (store, _) = await _toColors(tester);
    await tester.tap(find.byKey(const Key('preset_1')));
    await tester.pump();
    await _toReview(tester);
    await tester.tap(find.text('إنشاء التطبيق'));
    await tester.pumpAndSettle();
    final app = store.apps.single;
    expect(app.settings['primaryColor'], '#7C3AED');
    expect(app.settings['secondaryColor'], '#A855F7');
    expect(app.settings['themeMode'], 'light');
    store.dispose();
  });

  testWidgets('reset brings the app back to the default look', (tester) async {
    final (store, _) = await _toColors(tester);
    await _openLook(tester);
    await tester.tap(find.byKey(const Key('primary_#E11D48')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('look_reset')));
    await tester.pump();
    await _toReview(tester);
    expect(find.textContaining('IBM Plex · عادي'), findsOneWidget);
    await tester.tap(find.text('إنشاء التطبيق'));
    await tester.pumpAndSettle();
    final app = store.apps.single;
    expect(app.settings['themeMode'], 'light');
    expect(app.settings.containsKey('primaryColor'), isFalse);
    store.dispose();
  });

  testWidgets('the default look is light with no colors stored', (
    tester,
  ) async {
    final (store, _) = await _toColors(tester, create: true);
    final app = store.apps.single;
    expect(app.settings['themeMode'], 'light');
    expect(app.settings.containsKey('primaryColor'), isFalse);
    expect(app.settings.containsKey('secondaryColor'), isFalse);
    store.dispose();
  });

  testWidgets('a card and background color are saved too', (tester) async {
    final (store, _) = await _toColors(tester);
    await _openLook(tester);
    await tester.tap(find.byKey(const Key('card_#111827')));
    await tester.pump();
    await _openLook(tester);
    await tester.tap(find.byKey(const Key('background_#111827')));
    await tester.pump();
    await _toReview(tester);
    await tester.tap(find.text('إنشاء التطبيق'));
    await tester.pumpAndSettle();
    final app = store.apps.single;
    expect(app.settings['cardColor'], '#111827');
    expect(app.settings['backgroundColor'], '#111827');
    store.dispose();
  });

  test('the saved colors reach the build blueprint', () async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final app = await store.create(
      name: 'متجر ورد',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
      theme: {
        'themeMode': 'dark',
        'primaryColor': '#E11D48',
        'secondaryColor': '#F59E0B',
        'cardColor': '#1F2937',
        'backgroundColor': '#0B0B0F',
      },
    );
    final bp = localBlueprint(
      template: app.templateId,
      features: app.components,
      settings: app.settings,
    );
    expect(bp['themeMode'], 'dark');
    expect(bp['primaryColor'], '#E11D48');
    expect(bp['secondaryColor'], '#F59E0B');
    expect(bp['cardColor'], '#1F2937');
    expect(bp['backgroundColor'], '#0B0B0F');
    store.dispose();
  });

  test('setTheme saves the look and keeps the rest of the settings', () async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final app = await store.create(
      name: 'متجر ورد',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    await store.setTheme(
      app.id,
      themeMode: 'dark',
      primaryColor: '#0EA5E9',
      secondaryColor: '#111827',
    );
    expect(store.byId(app.id)!.settings['themeMode'], 'dark');
    expect(store.byId(app.id)!.settings['primaryColor'], '#0EA5E9');
    expect(store.byId(app.id)!.settings['template'], 'store');
    await store.setTheme(app.id, themeMode: 'light');
    expect(store.byId(app.id)!.settings['themeMode'], 'light');
    expect(
      store.byId(app.id)!.settings.containsKey('primaryColor'),
      isFalse,
      reason: 'clearing the color removes it, so the build uses its default',
    );
    store.dispose();
  });
}
