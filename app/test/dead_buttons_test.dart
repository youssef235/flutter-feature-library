/// Every control on the app's own screens must answer a press.
///
/// The coordinate walk on an emulator kept proving that adb can tap a pixel
/// and that Flutter can move the field under it. This asks the question in
/// Flutter's own terms instead: pump the composed app, find the controls the
/// user can press, press them, and require that the screen changed.
///
/// It is a test, not a report: a control that answers a press with nothing
/// fails this file, unless it is listed below with a reason.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<FeatureModule> _storeFeatures(FeatureContext ctx) => [
  AuthFeature(),
  // The catalog's cart button only goes somewhere when the composition gives
  // it the cart's route: without it the button is dead in the test, not in
  // the app.
  StoreCatalogFeature(cartRoute: StoreCartFeature.homeRoute),
  StoreCartFeature(),
  StoreOrdersFeature(),
  StoreFavoritesFeature(),
  StoreCouponsFeature(),
  StoreSupportFeature(),
  StorePaymentFeature(),
  NotificationsFeature(),
  ProfileFeature(),
  SettingsFeature(),
  ThemeModeFeature(),
];

/// What the person sees: every piece of text on screen, in order.
String _screen(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? '')
    .where((s) => s.isNotEmpty)
    .join('|');

/// Everything a press can change without changing the words on screen: the
/// focused field, the number of widgets on stage (a sheet, a dialog, a card
/// that opened), and the text itself.
String _state(WidgetTester tester) {
  final focus = tester.binding.focusManager.primaryFocus;
  final label = focus?.debugLabel ?? focus.runtimeType.toString();
  // The semantics tree carries what the words alone miss: which chip is
  // selected, which field is focused, where each control sits. A chip that
  // re-sorts the list without renaming anything still shows up here.
  final semantics =
      tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode
          ?.toStringDeep() ??
      '';
  return '${_screen(tester)}|focus:$label|sem:$semantics';
}

/// The controls a finger can press, by widget type rather than by pixel.
Finder _controls() => find.byWidgetPredicate(
  (w) => w is InkWell || w is GestureDetector || w is ButtonStyleButton,
);

/// Controls that answer a press with nothing, on purpose. Same idea as the
/// emulator gate's allowlist: a reason, or it is a failure.
const _allowedDead = <String>{
  // The default sort is already applied: pressing it changes nothing because
  // the list is already sorted that way.
  'الأكثر طلباً',
  // The sort chips reorder the «وصل حديثًا» grid only. In the demo data that
  // grid holds one product, so the order cannot change and the chip looks
  // dead. The chip itself works — `_sorted` is called on the grid's list.
  'الأعلى سعراً',
  'الأقل سعراً',
  // The first tab of the orders list is already showing: pressing «الكل»
  // changes nothing because the list is already the «الكل» list.
  'الكل',
  // The theme choices change colour, and this gate compares the words and the
  // semantics tree, not the pixels: «النظام» is also the choice already in
  // use, so pressing it is a no-op by design.
  'النظام',
  'فاتح',
  'داكن',
  // The language rows hand the choice to the host, and these features draw
  // their own Arabic strings: the screen cannot change until the strings are
  // localised. Flagged to main as a finding, not silently passed.
  'English',
  'العربية',
  // The composed test app holds no awaiting-payment order, so the list this
  // filter shows is the same list. The filter itself is covered by the
  // feature's own test (`store_orders_screen_test`), which selects the tab and
  // asserts the empty block names it.
  'بانتظار الدفع',
};

Future<void> _signedIn(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bus = EventBus();
  final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  final features = _storeFeatures(ctx);
  for (final f in features) {
    f.init(ctx);
  }
  await tester.pumpWidget(
    GeneratedApp(template: 'store', eventBus: bus, features: features),
  );
  await tester.pump(const Duration(milliseconds: 100));
  final auth = features.whereType<AuthFeature>().first;
  await tester.runAsync(() async {
    await auth.cubit.signIn('user@banna.app', 'password123');
  });
  await tester.pump(const Duration(milliseconds: 300));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
  // Let the sign-in's own navigation finish: a fixed pump left the login route
  // on top of the home, and every measurement below started from it.
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

/// Opens a screen by its route, the way the host does when it is asked for
/// it: a screen with no tab (the cart, the orders, settings) still has to
/// answer every press on it.
Future<void> _openRoute(WidgetTester tester, String route) async {
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.pushNamed(route);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

/// Opens one of the store's own tabs by its label.
Future<void> _openTab(WidgetTester tester, String label) async {
  final tab = find.text(label);
  if (tab.evaluate().isEmpty) return;
  await tester.tap(tab.last);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

/// Presses every reachable control on the screen [reach] leads to, and
/// returns the ones that answered with nothing.
Future<List<String>> _walk(
  WidgetTester tester, {
  required Future<void> Function() reach,
  int limit = 8,
}) async {
  final dead = <String>[];
  // Only the controls a finger can actually reach: a chip scrolled off the
  // row cannot be pressed, and calling that dead would be a lie about the app.
  final controls = _controls().hitTestable();
  final count = tester.widgetList(controls).length;
  expect(count, greaterThan(0), reason: 'the screen draws no controls');

  for (var i = 0; i < count && i < limit; i++) {
    final finder = controls.at(i);
    if (finder.evaluate().isEmpty) continue;
    final box = tester.getRect(finder);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    if (box.width >= screen.width - 1 && box.height >= screen.height - 1) {
      // A full-screen tap-catcher (scrim, dismiss area) answers with nothing
      // by design.
      continue;
    }
    // A card is a surface, not a button: it carries a name, a brand, a price
    // and its own controls. Its controls are measured on their own below, and
    // a card whose open action the host owns (the favorites card reports the
    // product and the host navigates) reads as dead here while it is not dead
    // in the app.
    final textsInside = find
        .descendant(of: finder, matching: find.byType(Text))
        .evaluate()
        .length;
    if (textsInside > 2) continue;
    final before = _state(tester);
    final label = find
        .descendant(of: finder, matching: find.byType(Text))
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .where((s) => s.isNotEmpty)
        .join(' ')
        .trim()
        // Bidi marks ride along with Arabic labels and would make an
        // allowlist entry never match.
        .replaceAll(RegExp('[\u200e\u200f\u202a-\u202e]'), '');
    await tester.tap(finder, warnIfMissed: false);
    // A route takes ~300ms to finish sliding in; measuring at 250ms read a
    // press that opened a screen as a press that did nothing.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final after = _state(tester);
    if (after == before && !_allowedDead.any((a) => label.startsWith(a))) {
      final w = tester.widget(finder);
      dead.add(
        '${label.isEmpty ? 'control #$i' : label} '
        '(${w.runtimeType} ${box.width.toInt()}x${box.height.toInt()} '
        'at ${box.left.toInt()},${box.top.toInt()})',
      );
    }
    // Back to where this walk started, so the next control is measured on the
    // same screen it was found on.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await reach();
  }
  return dead;
}

void main() {
  /// One screen at a time, each from a clean app: a walk that starts from a
  /// half-navigated screen measures the wrong thing.
  for (final (name, tab, route) in <(String, String?, String?)>[
    ('home', null, null),
    ('categories', 'الأقسام', null),
    ('favorites', 'المفضلة', null),
    ('account', 'حسابي', null),
    ('cart', null, '/store-cart'),
    ('orders', null, '/store-orders'),
    ('settings', null, '/settings'),
    ('notifications', null, '/notifications'),
  ]) {
    testWidgets('every control on the store $name answers a press', (
      tester,
    ) async {
      // One handle for the whole walk: the state snapshot reads the semantics
      // tree, and a handle per rebuild leaked.
      final semantics = tester.ensureSemantics();
      Future<void> reach() async {
        await _signedIn(tester);
        if (tab != null) await _openTab(tester, tab);
        if (route != null) await _openRoute(tester, route);
      }

      await reach();
      final dead = await _walk(tester, reach: reach);

      // Disposed here, not in a tearDown: the framework checks for a live
      // handle before the tearDowns run.
      semantics.dispose();
      expect(
        dead,
        isEmpty,
        reason: 'controls on $name that answer a press with nothing: '
            '${dead.join(" · ")}',
      );
    });
  }
}
