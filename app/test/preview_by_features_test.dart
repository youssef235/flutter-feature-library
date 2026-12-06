import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart' show AppTemplate;
import 'package:banna_app/composition_closure.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/preview_session.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/inline_preview.dart';

import 'generated/feature_routes.dart';

import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The preview follows the features the owner selected: the parent passes them
/// as `?f=a,b`, the iframe checks every id against the template's own
/// components and hides the tabs (and المزيد entries) of the others.
void main() {
  EmbedRoute? parse(String fragment) =>
      EmbedRoute.parse(Uri.parse('https://x.test/#$fragment'));

  group('the embed route reads the selection', () {
    test('ids of the template are kept, in order, once', () {
      final r = parse(
        '/preview-embed/tpl-store?f=store_catalog,store_cart,store_cart',
      )!;
      expect(r.templateId, 'store');
      expect(r.features, ['store_catalog', 'store_cart']);
    });

    test('unknown, foreign and malformed ids are dropped', () {
      final r = parse(
        '/preview-embed/tpl-store?f=store_catalog,booking_flow,../x,%00,A,'
        'store_nope',
      )!;
      expect(r.features, ['store_catalog']);
    });

    test('nothing valid or no query means the whole template', () {
      expect(parse('/preview-embed/tpl-store')!.features, isNull);
      expect(parse('/preview-embed/tpl-store?f=')!.features, isNull);
      expect(
        parse('/preview-embed/tpl-store?f=booking_flow')!.features,
        isNull,
      );
      expect(parse('/preview-embed/tpl-store?f=%')!.features, isNull);
      expect(parse('/preview-embed/tpl-store?x=store_cart')!.features, isNull);
    });

    test('a rejected template id never carries features', () {
      final r = parse('/preview-embed/tpl-nope?f=store_cart')!;
      expect(r.isValid, isFalse);
      expect(r.features, isNull);
    });

    test('the parent builds the URL with the same check and no token', () {
      final u = EmbedRoute.urlFor(
        'store',
        features: ['store_catalog', 'booking_flow', 'store_orders'],
      );
      expect(u, '/#/preview-embed/tpl-store?f=store_catalog,store_orders');
      expect(u.contains('token'), isFalse);
      expect(EmbedRoute.urlFor('store'), '/#/preview-embed/tpl-store');
      expect(
        EmbedRoute.urlFor('store', features: ['booking_flow']),
        '/#/preview-embed/tpl-store',
      );
      expect(parse(u.substring(2))!.features, [
        'store_catalog',
        'store_orders',
      ]);
    });

    test('every feature that is not in the composition is hidden', () {
      final hidden = EmbedRoute.hiddenRoutes(
        composition: compositionClosure(['store_catalog']),
        routesByFeature: routesByFeature,
      );
      // another component of the template, and the basics that were not picked
      for (final f in [
        'store_cart',
        'profile',
        'settings',
        'notifications',
        'theme_mode',
      ]) {
        expect(hidden, containsAll(routesByFeature[f] ?? const []), reason: f);
      }
      // sign-in always stays (every composed app has it), and so do the picks
      for (final f in ['auth', 'store_catalog']) {
        expect(
          hidden.intersection((routesByFeature[f] ?? const []).toSet()),
          isEmpty,
          reason: f,
        );
      }
    });

    test(
      'a picked basic is not hidden, and what a pick needs comes with it',
      () {
        final hidden = EmbedRoute.hiddenRoutes(
          composition: compositionClosure([
            'store_catalog',
            'settings',
            'store_cart',
          ]),
          routesByFeature: routesByFeature,
        );
        for (final f in ['settings', 'store_cart', 'store_catalog']) {
          expect(
            hidden.intersection((routesByFeature[f] ?? const []).toSet()),
            isEmpty,
            reason: f,
          );
        }
        expect(
          hidden,
          containsAll(routesByFeature['notifications'] ?? const []),
        );
      },
    );

    test('the basics are valid selections, same list as the wizard', () {
      expect(EmbedRoute.coreFeatures, AppTemplate.core);
      expect(
        EmbedRoute.validFeatures('restaurant', [
          'settings',
          'notifications',
          'theme_mode',
          'catalog',
        ]),
        ['settings', 'notifications', 'theme_mode', 'catalog'],
      );
    });
  });

  group('the preview shows the selected tabs only', () {
    Future<void> open(WidgetTester t, String fragment) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final bus = EventBus();
      final ctx = FeatureContext(
        eventBus: bus,
        storage: InMemoryKeyValueStore(),
      );
      PreviewSession.debugFetchToken = (id) async => 'appuser';
      addTearDown(() => PreviewSession.debugFetchToken = null);
      await t.pumpWidget(
        BannaApp(
          eventBus: bus,
          features: [
            AuthFeature()..init(ctx),
            ProfileFeature()..init(ctx),
            StoreCatalogFeature()..init(ctx),
            StoreCartFeature()..init(ctx),
            StoreOrdersFeature()..init(ctx),
            StoreFavoritesFeature()..init(ctx),
          ],
          apiClient: HttpApiClient(baseUrl: 'https://x.test'),
          embed: parse(fragment),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('the whole template when nothing is selected', (t) async {
      await open(t, '/preview-embed/tpl-store');
      // The store nav is the approved four tabs; cart and orders are rows in
      // the account tab, not tabs of their own.
      expect(find.text('الأقسام'), findsOneWidget);
      expect(find.text('المفضلة'), findsOneWidget);
      expect(find.text('حسابي'), findsOneWidget);
    });

    testWidgets('two features: the other tabs are gone', (t) async {
      await open(t, '/preview-embed/tpl-store?f=store_catalog,store_favorites');
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الأقسام'), findsOneWidget);
      expect(find.text('حسابي'), findsNothing);
    });

    testWidgets('without the profile the profile tab is gone', (t) async {
      await open(t, '/preview-embed/tpl-store?f=auth,store_catalog');
      expect(find.text('حسابي'), findsNothing);
      expect(find.text('الرئيسية'), findsOneWidget);
    });

    testWidgets('with the profile picked the profile tab stays', (t) async {
      await open(t, '/preview-embed/tpl-store?f=auth,profile,store_catalog');
      expect(find.text('حسابي'), findsOneWidget);
    });

    testWidgets('a different selection gives different tabs', (t) async {
      await open(t, '/preview-embed/tpl-store?f=store_catalog,store_cart');
      expect(find.text('الأقسام'), findsOneWidget);
      expect(find.text('المفضلة'), findsNothing);
    });
  });

  testWidgets('the panel hands the selection to the frame builder', (t) async {
    PreviewHost.frameBuilder = (ctx, id, attempt, onEvent) =>
        const SizedBox(key: Key('frame'));
    addTearDown(() => PreviewHost.frameBuilder = null);
    await t.pumpWidget(
      const MaterialApp(
        home: EmbeddedPreviewPanel(
          templateId: 'store',
          features: ['store_catalog'],
        ),
      ),
    );
    expect(find.byKey(const Key('frame')), findsOneWidget);
  });
}
