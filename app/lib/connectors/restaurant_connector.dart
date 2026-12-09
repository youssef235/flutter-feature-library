import 'restaurant/restaurant_address_to_orders_link.dart';
import 'restaurant/restaurant_addresses_part.dart';
import 'restaurant/restaurant_cart_part.dart';
import 'restaurant/restaurant_catalog_part.dart';
import 'restaurant/restaurant_checkout_link.dart';
import 'restaurant/restaurant_coupons_part.dart';
import 'restaurant/restaurant_dish_added_link.dart';
import 'restaurant/restaurant_favorite_to_cart_link.dart';
import 'restaurant/restaurant_hearts_link.dart';
import 'restaurant/restaurant_favorites_part.dart';
import 'restaurant/restaurant_loyalty_part.dart';
import 'restaurant/restaurant_order_placed_link.dart';
import 'restaurant/restaurant_orders_part.dart';
import 'restaurant/restaurant_rating_part.dart';
import 'restaurant/restaurant_support_part.dart';
import 'restaurant_part.dart';

/// Host wiring for the restaurant template's features, every part mounted.
///
/// Rule 11: restaurant features never import each other, so the host maps
/// their events onto each other's incoming contracts. The mapping lives in
/// the parts under `restaurant/`; this class is the full set of them. A build
/// that composes only some restaurant features uses
/// [ComposedRestaurantConnector] with the parts those features need
/// (tools/compose.dart), so this file, and with it every restaurant package,
/// is imported only when all the parts are composed. Every partner is
/// optional: a missing feature's part is skipped and nothing throws.
final class RestaurantConnector extends ComposedRestaurantConnector {
  RestaurantConnector({
    required super.eventBus,
    required super.features,
    required super.sessionUserId,
    required super.navigator,
    required super.restaurantId,
    required super.restaurantName,
  }) : super(
         parts: const [
           RestaurantCatalogPart(),
           RestaurantCartPart(),
           RestaurantOrdersPart(),
           RestaurantFavoritesPart(),
           RestaurantRatingPart(),
           RestaurantAddressesPart(),
           RestaurantCouponsPart(),
           RestaurantLoyaltyPart(),
           RestaurantSupportPart(),
           RestaurantDishAddedLink(),
           RestaurantCheckoutLink(),
           RestaurantFavoriteToCartLink(),
           RestaurantHeartsLink(),
           RestaurantOrderPlacedLink(),
           RestaurantAddressToOrdersLink(),
         ],
       );
}
