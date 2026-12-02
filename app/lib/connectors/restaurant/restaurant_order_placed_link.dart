import 'package:feature_orders/feature_orders.dart';
import 'package:feature_cart/feature_cart.dart';

import '../restaurant_part.dart';

/// Joins the orders and the cart: a placed order empties the cart.
final class RestaurantOrderPlacedLink extends RestaurantPart {
  const RestaurantOrderPlacedLink();

  @override
  void mount(RestaurantWiring w) {
    w.eventBus.on<OrderPlaced>().listen((_) {
      w.feature<CartFeature>()?.cubit.clearAll();
    });
  }
}
