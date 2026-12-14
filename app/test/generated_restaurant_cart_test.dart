/// A generated restaurant app must open its cart from the menu, exactly as
/// the platform preview does.
///
/// The bar and the header button were wired in `lib/main.dart` only (the
/// platform app), so a restaurant APK shipped a composed cart screen that
/// nothing opened: no pinned bar, no header button, and no row for `/cart` in
/// «المزيد». The preview showed the cart, the APK did not (Ahmed, 14 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/feature_hooks.g.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter/widgets.dart' show Key, Size;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('wireMenuCart gives the restaurant menu its cart entry points', () {
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final catalog = CatalogFeature()..init(ctx);
    final cart = CartFeature()..init(ctx);
    expect(catalog.cartBarBuilder, isNull);
    expect(catalog.headerActionBuilder, isNull);

    wireMenuCart(<FeatureModule>[catalog, cart], open: (_) {});

    expect(catalog.cartBarBuilder, isNotNull);
    expect(catalog.headerActionBuilder, isNotNull);
  });

  test('wireMenuCart leaves a build without the cart alone', () {
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final catalog = CatalogFeature()..init(ctx);

    wireMenuCart(<FeatureModule>[catalog], open: (_) {});

    expect(catalog.cartBarBuilder, isNull);
    expect(catalog.headerActionBuilder, isNull);
  });

  testWidgets('the menu of a generated restaurant app shows the cart button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final auth = AuthFeature()..init(ctx);
    final catalog = CatalogFeature()..init(ctx);
    final cart = CartFeature()..init(ctx);
    final features = <FeatureModule>[auth, catalog, cart];
    await tester.pumpWidget(
      GeneratedApp(template: 'restaurant', eventBus: bus, features: features),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    // The menu is the restaurant app's home tab, and its header carries the
    // cart button: this is the entry point the APK was missing.
    expect(find.byKey(const Key('menu.cart')), findsOneWidget);
  });
}
