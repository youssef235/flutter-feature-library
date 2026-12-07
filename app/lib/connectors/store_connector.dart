import 'store/store_add_to_cart_link.dart';
import 'store/store_cart_part.dart';
import 'store/store_catalog_part.dart';
import 'store/store_coupons_part.dart';
import 'store/store_favorites_part.dart';
import 'store/store_hearts_link.dart';
import 'store/store_order_confirmed_link.dart';
import 'store/store_order_placed_link.dart';
import 'store/store_orders_part.dart';
import 'store/store_payment_part.dart';
import 'store/store_support_part.dart';
import 'store_part.dart';

/// Host wiring for the store template's features, every part mounted.
///
/// Rule 11: store features never import each other, so the host maps their
/// events onto each other's incoming contracts. The mapping lives in the
/// parts under `store/`; this class is the full set of them. A build that
/// composes only some store features uses [ComposedStoreConnector] with the
/// parts those features need (tools/compose.dart), so this file, and with it
/// every store package, is imported only when all the parts are composed.
/// Every partner is optional: when a feature is not mounted its part of the
/// wiring is skipped and nothing throws.
final class StoreConnector extends ComposedStoreConnector {
  StoreConnector({
    required super.eventBus,
    required super.features,
    required super.sessionUserId,
    super.navigator,
    super.apiClient,
    super.customerName,
  }) : super(
         parts: const [
           StoreCatalogPart(),
           StoreCartPart(),
           StoreCouponsPart(),
           StoreFavoritesPart(),
           StorePaymentPart(),
           StoreOrdersPart(),
           StoreSupportPart(),
           StoreHeartsLink(),
           StoreAddToCartLink(),
           StoreOrderPlacedLink(),
           StoreOrderConfirmedLink(),
         ],
       );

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
}
