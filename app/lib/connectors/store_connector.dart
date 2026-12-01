import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:feature_store_support/feature_store_support.dart';

import 'connector.dart';

/// Host wiring for the store template's features.
///
/// Rule 11: store features never import each other, so the host maps their
/// events onto each other's incoming contracts. This class holds that
/// mapping. Every partner is optional: when a feature is not mounted its
/// part of the wiring is skipped and nothing throws.
final class StoreConnector extends Connector {
  StoreConnector({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
  });

  /// Feature ids this connector wires. A partner that is absent is ignored.
  static const wires = <String>{
    'store_catalog',
    'store_cart',
    'store_payment',
    'store_orders',
    'store_favorites',
    'store_coupons',
    'store_support',
  };

  final EventBus eventBus;
  final List<FeatureModule> features;

  /// The signed-in user's id, or null while signed out.
  final String? Function() sessionUserId;

  @override
  String get id => 'store';

  /// Mounted whenever the store catalog is composed; every other store
  /// feature is an optional partner.
  @override
  Set<String> get requires => const {'store_catalog'};

  T? _feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;

  @override
  void mount() {
    final catalog = _feature<StoreCatalogFeature>();
    final favs = _feature<StoreFavoritesFeature>();
    // The catalog's heart asks, the favorites feature persists, and the real
    // set of hearted ids flows back.
    if (favs != null && catalog != null) {
      Set<String> hearted() => {
        for (final f in favs.cubit.state.favorites) f.productId,
      };
      favs.cubit.stream.listen((s) {
        catalog.cubit.setFavoriteIds({
          for (final f in s.favorites) f.productId,
        });
      });
      eventBus.on<StoreFavoriteToggleRequested>().listen((e) async {
        final uid = sessionUserId();
        if (uid == null) {
          catalog.cubit.setFavoriteIds(hearted());
          return;
        }
        if (e.favorite) {
          final ok = await favs.cubit.add(
            uid,
            productId: e.productId,
            name: e.productName,
            price: e.price,
            rating: e.rating,
          );
          if (!ok) catalog.cubit.setFavoriteIds(hearted());
        } else {
          await favs.cubit.remove(uid, e.productId);
          catalog.cubit.setFavoriteIds(hearted());
        }
      });
    }
    // The catalog never imports the cart: the host maps
    // StoreProductAddedToCart onto the cart's incoming contract.
    eventBus.on<StoreProductAddedToCart>().listen((event) {
      _feature<StoreCartFeature>()?.cubit.addProduct(
        productId: event.productId,
        quantity: event.quantity,
        sizeLabel: event.sizeLabel,
        colorLabel: event.colorLabel,
      );
    });
    // A placed store order must show up in «طلباتي» right away, so the host
    // reloads the store orders list.
    eventBus.on<StoreOrderPlaced>().listen((_) {
      final uid = sessionUserId();
      if (uid == null) return;
      _feature<StoreOrdersFeature>()?.loadFor(uid);
    });
  }

  /// Loads the store group's per-user data. The payment screen loads its
  /// methods with total 0 until a checkout supplies a real total.
  @override
  void loadFor(String uid) {
    _feature<StoreCartFeature>()?.loadFor(uid);
    _feature<StoreCouponsFeature>()?.loadFor(uid);
    _feature<StoreFavoritesFeature>()?.loadFor(uid);
    _feature<StorePaymentFeature>()?.loadFor(uid, total: 0);
    _feature<StoreOrdersFeature>()?.loadFor(uid);
    _feature<StoreSupportFeature>()?.loadFor(uid);
  }

  @override
  String? get entryFeatureId => 'store_catalog';

  @override
  void ensureEntryLoaded() => ensureCatalogLoaded();

  /// The catalog entry route (re)loads when it opens without content.
  void ensureCatalogLoaded() {
    final catalog = _feature<StoreCatalogFeature>();
    if (catalog == null) return;
    if (catalog.cubit.state.status != StoreCatalogStatus.ready) {
      catalog.load();
    }
  }
}
