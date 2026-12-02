import 'package:feature_orders/feature_orders.dart';

import '../restaurant_part.dart';

/// Loads the user's orders, and shows the confirmation screen when an order
/// is placed.
final class RestaurantOrdersPart extends RestaurantPart {
  const RestaurantOrdersPart();

  @override
  void mount(RestaurantWiring w) {
    w.eventBus.on<OrderPlaced>().listen((_) {
      w.navigator()?.pushNamed(OrdersFeature.confirmRoute);
    });
  }

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<OrdersFeature>()?.loadFor(uid);
  }
}
