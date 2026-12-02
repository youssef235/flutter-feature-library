import 'package:feature_coupons/feature_coupons.dart';

import '../restaurant_part.dart';

/// Loads the coupons feature's per-user data on sign-in.
final class RestaurantCouponsPart extends RestaurantPart {
  const RestaurantCouponsPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<CouponsFeature>()?.loadFor(uid);
  }
}
