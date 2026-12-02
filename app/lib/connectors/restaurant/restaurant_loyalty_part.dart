import 'package:feature_loyalty/feature_loyalty.dart';

import '../restaurant_part.dart';

/// Loads the loyalty feature's per-user data on sign-in.
final class RestaurantLoyaltyPart extends RestaurantPart {
  const RestaurantLoyaltyPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<LoyaltyFeature>()?.loadFor(uid);
  }
}
