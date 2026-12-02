import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_cart/feature_cart.dart';

import '../restaurant_part.dart';

/// Joins favorites and the cart: "أضف للسلة" on a favorite lands on the cart.
final class RestaurantFavoriteToCartLink extends RestaurantPart {
  const RestaurantFavoriteToCartLink();

  @override
  void mount(RestaurantWiring w) {
    w.eventBus.on<FavoriteAddToCartRequested>().listen((event) {
      w.feature<CartFeature>()?.onDishAdded(
        itemId: event.itemId,
        itemName: event.itemName,
        quantity: 1,
        unitPrice: event.unitPrice,
      );
    });
  }
}
