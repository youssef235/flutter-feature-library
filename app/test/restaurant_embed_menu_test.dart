import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'the restaurant embed shows the menu and a dish lands in the cart through the connector',
    (t) async {
      // The restaurant home now stacks its shelves above the full list, so the
      // phone surface has to be tall enough for the whole page to be built.
      t.view.physicalSize = const Size(430, 2200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final bus = EventBus();
      final ctx = FeatureContext(
        eventBus: bus,
        storage: InMemoryKeyValueStore(),
      );
      final catalog = CatalogFeature()..init(ctx);
      final cart = CartFeature()..init(ctx);
      final features = <FeatureModule>[
        AuthFeature()..init(ctx),
        catalog,
        cart,
        OrdersFeature()..init(ctx),
        FavoritesFeature()..init(ctx),
        SettingsFeature()..init(ctx),
        ThemeModeFeature()..init(ctx),
      ];
      await t.pumpWidget(
        BannaApp(
          eventBus: bus,
          features: features,
          embed: EmbedRoute.parse(
            Uri.parse('https://x.test/#/preview-embed/tpl-restaurant'),
          ),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      expect(catalog.cubit.state.status, CatalogStatus.ready);
      // The dish is on a shelf and again in the full list, on purpose.
      expect(find.text('برجر كلاسيك'), findsWidgets);
      expect(t.takeException(), isNull);
      // The glue is the connector's: a dish event reaches the cart.
      bus.emit(
        const DishAddedToCart(
          itemId: 'd1',
          itemName: 'برجر',
          quantity: 2,
          totalPrice: 100,
        ),
      );
      await t.pump();
      expect(cart.cubit.state.cart.entries.single.quantity, 2);
    },
  );
}
