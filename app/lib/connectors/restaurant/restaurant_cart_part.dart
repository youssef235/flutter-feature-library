import 'package:feature_cart/feature_cart.dart';

import '../restaurant_part.dart';

/// Loads the cart feature's per-user data on sign-in.
final class RestaurantCartPart extends RestaurantPart {
  const RestaurantCartPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<CartFeature>()?.loadFor(uid);
  }
}
