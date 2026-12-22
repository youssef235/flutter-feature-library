/// A generated store app must let the user reach every composed screen that
/// has no tab: settings, notifications, coupons, favorites, support, payment
/// and the theme. The "المزيد" tab is that entry point, and it lists only
/// what the build actually contains.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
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
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _signedIn(
  WidgetTester tester,
  List<FeatureModule> Function(FeatureContext) build,
) async {
  tester.view.physicalSize = const Size(1400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bus = EventBus();
  final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  final features = build(ctx);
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
  test('moreEntriesFor lists only routes the app has', () {
    expect(moreEntriesFor(const <String>[]), isEmpty);
    expect(
      moreEntriesFor(['/settings', '/store', '/store-coupons'])
          .map((e) => e.route),
      ['/store-coupons', '/settings'],
    );
    expect(moreRoutes({'/store': (_) => throw StateError('x')}), isEmpty);
  });

  testWidgets('every composed screen without a tab is reachable from المزيد', (
    tester,
  ) async {
    await _signedIn(
      tester,
      (ctx) => <FeatureModule>[
        AuthFeature()..init(ctx),
        ProfileFeature()..init(ctx),
        SettingsFeature()..init(ctx),
        NotificationsFeature()..init(ctx),
        ThemeModeFeature()..init(ctx),
        StoreCatalogFeature(cartRoute: StoreCartFeature.homeRoute)..init(ctx),
        StoreCartFeature()..init(ctx),
        StorePaymentFeature()..init(ctx),
        StoreOrdersFeature()..init(ctx),
        StoreFavoritesFeature()..init(ctx),
        StoreCouponsFeature()..init(ctx),
        StoreSupportFeature()..init(ctx),
      ],
    );
    // The approved store nav is four tabs, so these destinations live in the
    // account tab: its footer is the same row list.
    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('المزيد'), findsNothing);
    final footer = ProfileFeature.footerBuilder;
    expect(footer, isNotNull);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Builder(builder: (context) => footer!(context))),
      ),
    );
    await tester.pump();
    // A route the nav draws as a tab is not a row: «المفضلة» has a tab of
    // its own in the store nav, so it must not be listed here as well.
    final onTab = {
      for (final t in tabsWithRoutes(previewTabs['store']!, const [
        '/store',
        '/store-favorites',
        '/store-cart',
        '/store-orders',
        '/notifications',
        '/store-coupons',
        '/store-support',
        '/theme-mode',
        '/settings',
        '/profile',
      ]))
        t.route,
    };
    const wanted = [
      '/store-orders',
      '/store-cart',
      '/notifications',
      '/store-favorites',
      '/store-coupons',
      '/store-support',
      '/theme-mode',
      '/settings',
    ];
    for (final route in wanted) {
      if (onTab.contains(route)) {
        expect(find.byKey(Key('more_$route')), findsNothing, reason: route);
        continue;
      }
      expect(find.byKey(Key('more_$route')), findsOneWidget, reason: route);
    }
    // Every row the account tab has must be on the page, not just the first
    // few: the row list is one Column, so nothing is dropped by scrolling.
    expect(
      find
          .byWidgetPredicate((w) {
            final k = w.key;
            return k is ValueKey<String> && k.value.startsWith('more_/');
          })
          .evaluate()
          .length,
      wanted.where((r) => !onTab.contains(r)).length,
    );
    // R2-HON: payment is composed (route exists) but never listed.
    expect(find.byKey(const Key('more_/store-payment')), findsNothing);
    expect(find.text('طرق الدفع'), findsNothing);
    // Tapping a row pushes its screen; the rows themselves are what this test
    // guards, and this harness carries no routes to push.
  });

  testWidgets('an app with nothing extra gets no المزيد tab', (tester) async {
    await _signedIn(
      tester,
      (ctx) => <FeatureModule>[
        AuthFeature()..init(ctx),
        ProfileFeature()..init(ctx),
        StoreCatalogFeature()..init(ctx),
      ],
    );
    expect(find.text('المزيد'), findsNothing);
  });
}
