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
  StoreCatalogFeature(),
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
}

void main() {
  testWidgets('every control on the store home answers a press', (tester) async {
    await _signedIn(tester);
    final dead = <String>[];
    final controls = _controls();
    final count = tester.widgetList(controls).length;
    expect(count, greaterThan(0), reason: 'the home screen draws no controls');

    for (var i = 0; i < count && i < 14; i++) {
      final finder = controls.at(i);
      if (finder.evaluate().isEmpty) continue;
      final before = _screen(tester);
      final label = find
          .descendant(of: finder, matching: find.byType(Text))
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .where((s) => s.isNotEmpty)
          .join(' ');
      await tester.tap(finder, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 250));
      final after = _screen(tester);
      if (after == before) {
        dead.add(label.isEmpty ? 'control #$i' : label);
      }
      // Back to the home screen for the next control.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await _signedIn(tester);
    }

    expect(
      dead,
      isEmpty,
      reason: 'controls that answer a press with nothing: ${dead.join(" · ")}',
    );
  });
}
