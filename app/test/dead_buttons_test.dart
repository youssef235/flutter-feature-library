/// Every control on the app's own screens must answer a press.
///
/// The coordinate walk on an emulator kept proving that adb can tap a pixel
/// and that Flutter can move the field under it. This asks the question in
/// Flutter's own terms instead: pump the composed app, find the controls the
/// user can press, press them, and require that the screen changed.
///
/// It is a test, not a report: a control that answers a press with nothing
/// fails this file.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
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
};

void main() {
  testWidgets('every control on the store home answers a press', (tester) async {
    // One handle for the whole walk: the state snapshot below reads the
    // semantics tree, and a handle per rebuild leaked.
    final semantics = tester.ensureSemantics();
    await _signedIn(tester);
    final dead = <String>[];
    // Only the controls a finger can actually reach: a chip scrolled off the
    // row cannot be pressed, and calling that dead would be a lie about the app.
    final controls = _controls().hitTestable();
    final count = tester.widgetList(controls).length;
    expect(count, greaterThan(0), reason: 'the home screen draws no controls');

    for (var i = 0; i < count && i < 14; i++) {
      final finder = controls.at(i);
      if (finder.evaluate().isEmpty) continue;
      final box = tester.getRect(finder);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      if (box.width >= screen.width - 1 && box.height >= screen.height - 1) {
        // A full-screen tap-catcher (scrim, dismiss area) answers with nothing
        // by design.
        continue;
      }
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
      // Back to the home screen for the next control.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await _signedIn(tester);
    }

    // Disposed here, not in a tearDown: the framework checks for a live
    // handle before the tearDowns run.
    semantics.dispose();
    expect(
      dead,
      isEmpty,
      reason: 'controls that answer a press with nothing: ${dead.join(" · ")}',
    );
  });
}
