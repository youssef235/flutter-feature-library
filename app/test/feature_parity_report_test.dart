import 'package:app_core/app_core.dart';
import 'package:banna_app/composition_closure.dart';
import 'package:banna_app/generated/registry.g.dart';
import 'package:banna_app/host/feature_hooks.g.dart';
import 'package:banna_app/host/registry_env.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:banna_app/ui/pui.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_support/feature_support.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'generated/feature_routes.dart';

/// The parity report the owner asked for: for every feature of a template,
/// prove the screen a user reaches really builds (not a placeholder), and
/// that no action button on it sits disabled. A feature that works in the
/// preview and is dead in the app is what this is meant to catch before he
/// finds it.
///
/// Per screen it checks: the route is one the shell really offers, pushing it
/// raises no exception, it is not a placeholder ("قريبًا" and friends), it has
/// something to touch at all, and no button on it is disabled.
///
/// What it does NOT check: that an action does the right thing against a live
/// backend, and the screens that only open with data (a product detail, a
/// checkout). Those are counted as uncovered in the report, and the E2E owns
/// them.
void main() {
  testWidgets('store: every feature screen builds and its actions are wired', (
    t,
  ) async {
    await _report(t, template: 'store', build: _storeFeatures);
  });

  testWidgets('restaurant: every feature screen builds and its actions are '
      'wired', (t) async {
    await _report(t, template: 'restaurant', build: _restaurantFeatures);
  });
}

List<FeatureModule> _storeFeatures(FeatureContext ctx) => buildRegistry(
  RegistryEnv(
    context: ctx,
    apiClient: null,
    authConfig: const AuthConfig(socialLogin: false),
    authBasePath: '/auth',
    themeModeConfig: themeModeConfigFor(dark: false),
  ),
);

List<FeatureModule> _restaurantFeatures(FeatureContext ctx) => <FeatureModule>[
  AuthFeature()..init(ctx),
  CatalogFeature()..init(ctx),
  CartFeature()..init(ctx),
  OrdersFeature()..init(ctx),
  FavoritesFeature()..init(ctx),
  RatingFeature()..init(ctx),
  AddressesFeature()..init(ctx),
  CouponsFeature()..init(ctx),
  LoyaltyFeature()..init(ctx),
  SupportFeature()..init(ctx),
  SettingsFeature()..init(ctx),
  ThemeModeFeature()..init(ctx),
];

/// Mounts [template]'s preview, opens every screen the shell offers, and
/// fails with the report when one of them is broken.
Future<void> _report(
  WidgetTester t, {
  required String template,
  required List<FeatureModule> Function(FeatureContext) build,
}) async {
  t.view.physicalSize = const Size(430, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);

  final preset = Presets.byId(template);
  expect(preset, isNotNull, reason: 'the $template template must exist');

  final bus = EventBus();
  final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  final features = build(ctx);
  await t.pumpWidget(
    BannaApp(
      eventBus: bus,
      features: features,
      embed: EmbedRoute.parse(
        Uri.parse(
          'https://x.test${EmbedRoute.urlForLook(template, features: preset!.components)}',
        ),
      ),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
  expect(
    find.byType(PreviewShell),
    findsOneWidget,
    reason: 'the $template preview must be up before its screens are checked',
  );

  // The composition the app really builds for this template: a feature the
  // closure leaves out is hidden from the preview, so its screens are not
  // part of the report.
  final built = <String>{for (final f in features) f.id};
  final composed = <String>{...compositionClosure(preset.components)}
      .intersection(built);
  final featureRoutes = <String>{
    for (final id in composed) ...?routesByFeature[id],
  };

  // The screens a user can actually open: the shell's tabs and its
  // "المزيد" rows. A dead feature shows up here and nowhere else.
  final openable = <String>{
    for (final tab in tabsWithRoutes(previewTabs[template]!, featureRoutes))
      tab.route,
    for (final entry in moreEntriesFor(featureRoutes)) entry.route,
  };

  final rows = <String>[];
  final broken = <String>[];
  var buttons = 0;
  var taps = 0;
  for (final route in openable) {
    final got = await _visit(t, route);
    buttons += got.buttons;
    taps += got.taps;
    final problem = got.problem;
    if (problem != null) {
      broken.add('${_featureOf(route)} $route: $problem');
    }
    rows.add(
      '${_featureOf(route)} | $route | أزرار ${got.buttons} | '
      'لمسات ${got.taps} | ${problem ?? 'ok'}',
    );
  }

  // Routes of the composed features that only open with data: named so the
  // report never reads as "everything is covered".
  final uncovered = <String>[
    for (final e in routesByFeature.entries)
      if (composed.contains(e.key))
        for (final r in e.value)
          if (!openable.contains(r)) r,
  ];

  // ignore: avoid_print
  print(
    'PARITY $template: ${openable.length} screens opened, '
    '$buttons buttons, $taps tap targets, ${broken.length} broken, '
    '${uncovered.length} need data (not covered)\n'
    '${rows.join('\n')}\n'
    'needs data: ${uncovered.join(', ')}',
  );
  expect(
    broken,
    isEmpty,
    reason:
        'a screen that does not open in the preview is dead in the app '
        'too:\n${broken.join('\n')}',
  );
}

/// Which feature owns [route], for the report.
String _featureOf(String route) {
  for (final e in routesByFeature.entries) {
    if (e.value.contains(route)) return e.key;
  }
  return 'more';
}

class _Visit {
  const _Visit(this.problem, this.buttons, this.taps);

  final String? problem;

  /// Buttons: the controls where a disabled state would be a dead action.
  final int buttons;

  /// Rows and cards a tap opens. Counted so a screen with nothing to touch
  /// is visible in the report instead of reading as a pass.
  final int taps;
}

/// Pushes [route] and reports what is wrong with it, or null when it is fine.
Future<_Visit> _visit(WidgetTester t, String route) async {
  final nav = t.state<NavigatorState>(find.byType(Navigator).first);
  nav.pushNamed(route);
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
  final error = t.takeException();
  if (error != null) {
    nav.pop();
    await t.pump();
    return _Visit('مش بتفتح (${error.runtimeType})', 0, 0);
  }
  if (find.textContaining('قريبًا').evaluate().isNotEmpty) {
    nav.pop();
    await t.pump();
    return const _Visit('placeholder', 0, 0);
  }

  var buttons = 0;
  final off = <String>[];
  for (final e in find.byType(ButtonStyleButton).evaluate()) {
    final b = e.widget as ButtonStyleButton;
    buttons++;
    if (b.enabled) continue;
    final label = _labelOf(e);
    if (label.isEmpty) continue;
    off.add(label);
  }
  for (final e in find.byType(PuiButton).evaluate()) {
    final b = e.widget as PuiButton;
    buttons++;
    if (b.onPressed != null && !b.loading) continue;
    off.add(b.label);
  }
  for (final e in find.byType(IconButton).evaluate()) {
    final b = e.widget as IconButton;
    buttons++;
    if (b.onPressed != null) continue;
    off.add('زر أيقونة');
  }
  final taps = find
      .byWidgetPredicate(
        (w) =>
            (w is GestureDetector && w.onTap != null) ||
            (w is InkWell && w.onTap != null),
      )
      .evaluate()
      .length;

  nav.pop();
  await t.pump();
  final dead = off.isEmpty ? null : 'أزرار متعطّلة: ${off.join('، ')}';
  return _Visit(
    dead ?? (buttons + taps == 0 ? 'مفيش أي عنصر تفاعلي' : null),
    buttons,
    taps,
  );
}

/// The visible text inside [e], for naming a button in the report.
String _labelOf(Element e) {
  final texts = <String>[];
  void walk(Element x) {
    final w = x.widget;
    if (w is Text && w.data != null) texts.add(w.data!);
    x.visitChildren(walk);
  }

  e.visitChildren(walk);
  return texts.join(' ').trim();
}
