import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_cart/feature_cart.dart';

import '../restaurant_part.dart';

/// Joins the catalog and the cart: the cart never imports the catalog, so
/// DishAddedToCart lands on the cart's incoming contract.
final class RestaurantDishAddedLink extends RestaurantPart {
  const RestaurantDishAddedLink();

  @override
  void mount(RestaurantWiring w) {
    w.eventBus.on<DishAddedToCart>().listen((event) {
      w.feature<CartFeature>()?.onDishAdded(
        itemId: event.itemId,
        itemName: event.itemName,
        sizeLabel: event.sizeLabel,
        extraLabels: event.extraLabels,
        quantity: event.quantity,
        unitPrice: event.totalPrice / event.quantity,
      );
    });
  }
}
