import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/pages/design_section.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/inline_preview.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

class _Stub extends FeatureModule {
  _Stub(this.id);
  @override
  final String id;
  @override
  String get title => id;
  @override
  Map<String, WidgetBuilder> get routes => const {};
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

Future<AuthFeature> _auth() async {
  final kv = InMemoryKeyValueStore();
  kv.write(
    AuthCubit.sessionKey,
    '{"userId":"user-1","email":"y@b.app","displayName":"ي","token":"a.b.c"}',
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return auth;
}

/// The dashboard's own app page (`#/apps/<id>`) for one fresh app.
Future<(AppsStore, String)> _pumpDetails(WidgetTester tester) async {
  MidnightThemeConfig.reset();
  MidnightThemeConfig.light = true;
  // Tall enough that the design section and the preview are both laid out,
  // so a tap on a colour circle lands on a real box.
  tester.view.physicalSize = const Size(1440, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final api = MemoryAppsApi();
  final created = await api.create(
    'user-1',
    name: 'متجر ورد',
    settings: {
      'template': 'store',
      'features': ['auth', 'store_catalog'],
    },
  );
  final store = AppsStore.memory(api: api)..bindUser('user-1');
  final auth = await tester.runAsync(_auth);
  addTearDown(store.dispose);
  await store.load();
  final features = <FeatureModule>[
    auth!,
    for (final id in componentInfo.keys)
      if (id != 'auth') _Stub(id),
  ];
  await tester.pumpWidget(
    MaterialApp(
      theme: Midnight.theme(MidnightTint.platform),
      home: DashAppDetailsPage(
        store: store,
        features: features,
        appId: created.id,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  return (store, created.id);
}

void main() {
  testWidgets('the dashboard app page carries the design section', (
    tester,
  ) async {
    await _pumpDetails(tester);

    expect(find.byType(DesignSection), findsOneWidget);
    // The four colour circles, and no dark chip (platform_flags).
    expect(find.byKey(const Key('design.primary')), findsOneWidget);
    expect(find.byKey(const Key('design.secondary')), findsOneWidget);
    expect(find.byKey(const Key('design.card')), findsOneWidget);
    expect(find.byKey(const Key('design.background')), findsOneWidget);
    expect(find.byKey(const Key('design.mode.dark')), findsNothing);
  });

  testWidgets('a colour picked here saves the build keys and reaches the '
      'preview', (tester) async {
    final (store, id) = await _pumpDetails(tester);

    await tester.tap(find.byKey(const Key('design.primary')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('custom_color_hex')),
      'FFF1E6',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('custom_color_use')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('design.card')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('custom_color_hex')),
      '101010',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('custom_color_use')));
    await tester.pumpAndSettle();

    // The same settings keys the wizard writes and every build reads.
    final settings = store.byId(id)!.settings;
    expect(settings['primaryColor'], '#FFF1E6');
    expect(settings['cardColor'], '#101010');
    expect(settings['themeMode'], 'light');
    // A colour the owner did not pick is left out, so the build keeps its own
    // default for it.
    expect(settings.containsKey('secondaryColor'), isFalse);
    expect(settings.containsKey('backgroundColor'), isFalse);

    // The preview panel is handed the app's saved look, which is what the
    // frame is keyed on: a new look is a new frame, not the old one kept.
    final panel = tester.widget<EmbeddedPreviewPanel>(
      find.byType(EmbeddedPreviewPanel),
    );
    expect(panel.look['p'], 'FFF1E6');
    expect(
      panel.look,
      EmbedRoute.lookOf(store.byId(id)!.settings, name: store.byId(id)!.name),
    );
  });

  testWidgets('a font pick saves on the app so the next build draws it', (
    tester,
  ) async {
    final (store, id) = await _pumpDetails(tester);
    expect(store.byId(id)!.settings['fontFamily'], isNull);
    await tester.tap(find.byKey(const Key('design.font.cairo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(store.byId(id)!.settings['fontFamily'], 'cairo');
    final chip = tester.widget<Text>(find.text('Cairo'));
    expect(chip.style?.fontFamily, 'Cairo');
  });

  testWidgets('a corner pick saves the scale the generated app multiplies', (
    tester,
  ) async {
    final (store, id) = await _pumpDetails(tester);
    expect(store.byId(id)!.settings['radiusScale'], isNull);
    await tester.tap(find.byKey(const Key('design.radius.1.6')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(store.byId(id)!.settings['radiusScale'], '1.6');
  });
}
