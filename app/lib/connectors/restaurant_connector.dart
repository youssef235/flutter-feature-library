import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_support/feature_support.dart';
import 'package:material_ui/material_ui.dart' show NavigatorState;

import 'connector.dart';

/// Host wiring for the restaurant template's features.
///
/// Rule 11: restaurant features never import each other, so the host maps
/// their events onto each other's incoming contracts. The mapping is the one
/// `main.dart` wires inline for the platform app, moved here unchanged so a
/// generated restaurant app gets it from the same engine. Every partner is
/// optional: a missing feature's part is skipped and nothing throws.
final class RestaurantConnector extends Connector {
  RestaurantConnector({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
    required this.navigator,
    required this.restaurantId,
    required this.restaurantName,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;
  final String? Function() sessionUserId;

  /// The host navigator, or null before it exists.
  final NavigatorState? Function() navigator;

  /// Empty means the catalog is not told which restaurant to load.
  final String restaurantId;
  final String restaurantName;

  @override
  String get id => 'restaurant';

  /// Mounted whenever the menu is composed; every other feature is optional.
  @override
  Set<String> get requires => const {'catalog'};

  T? _feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;

  @override
  void mount() {
    // The cart never imports the catalog: DishAddedToCart lands on the
    // cart's incoming contract.
    eventBus.on<DishAddedToCart>().listen((event) {
      _feature<CartFeature>()?.onDishAdded(
        itemId: event.itemId,
        itemName: event.itemName,
        sizeLabel: event.sizeLabel,
        extraLabels: event.extraLabels,
        quantity: event.quantity,
        unitPrice: event.totalPrice / event.quantity,
      );
    });
    // Orders never imports the cart: snapshot the cart on checkout.
    eventBus.on<CheckoutRequested>().listen((event) {
      final cart = _feature<CartFeature>()?.cubit.state.cart;
      if (cart == null || cart.isEmpty) return;
      _feature<OrdersFeature>()?.onCheckoutRequested(
        CheckoutCart(
          restaurantName: restaurantName,
          lines: [
            for (final entry in cart.entries)
              OrderLine(
                itemName: entry.itemName,
                quantity: entry.quantity,
                customization: entry.customizationSummary.isEmpty
                    ? null
                    : entry.customizationSummary,
                unitPrice: entry.unitPrice,
              ),
          ],
          subtotal: cart.subtotal,
          couponCode: cart.coupon?.code,
          discount: cart.discount,
          serviceFee: cart.serviceFee,
        ),
      );
      navigator()?.pushNamed(OrdersFeature.checkoutRoute);
    });
    // Favorites never imports the cart: "أضف للسلة" lands on the cart.
    eventBus.on<FavoriteAddToCartRequested>().listen((event) {
      _feature<CartFeature>()?.onDishAdded(
        itemId: event.itemId,
        itemName: event.itemName,
        quantity: 1,
        unitPrice: event.unitPrice,
      );
    });
    // A placed order empties the cart and shows the confirmation screen.
    eventBus.on<OrderPlaced>().listen((event) {
      _feature<CartFeature>()?.cubit.clearAll();
      navigator()?.pushNamed(OrdersFeature.confirmRoute);
    });
    // The user's default address becomes the checkout's delivery address.
    final addresses = _feature<AddressesFeature>()?.cubit;
    if (addresses != null) {
      void forward(AddressesState st) {
        final d = st.defaultAddress;
        _feature<OrdersFeature>()?.onDeliveryAddressChanged(
          d == null ? null : '${d.label} — ${d.details}',
        );
      }

      forward(addresses.state);
      addresses.stream.listen(forward);
    }
  }

  /// The restaurant group's per-user data (same set as main.dart).
  @override
  void loadFor(String uid) {
    _feature<CartFeature>()?.loadFor(uid);
    _feature<OrdersFeature>()?.loadFor(uid);
    _feature<FavoritesFeature>()?.loadFor(uid);
    _feature<RatingFeature>()?.loadFor(uid);
    _feature<AddressesFeature>()?.loadFor(uid);
    _feature<CouponsFeature>()?.loadFor(uid);
    _feature<LoyaltyFeature>()?.loadFor(uid);
    _feature<SupportFeature>()?.loadFor(uid);
  }

  @override
  String? get entryFeatureId => 'catalog';

  @override
  void ensureEntryLoaded() => ensureCatalogLoaded();

  /// The menu loads its restaurant when its entry route opens without
  /// content (initial or failed) and a restaurant id is known.
  void ensureCatalogLoaded() {
    final catalog = _feature<CatalogFeature>();
    if (catalog == null) return;
    final s = catalog.cubit.state.status;
    if ((s == CatalogStatus.initial || s == CatalogStatus.failure) &&
        restaurantId.isNotEmpty) {
      catalog.loadRestaurant(restaurantId);
    }
  }
}
