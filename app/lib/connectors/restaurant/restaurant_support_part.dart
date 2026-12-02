import 'package:feature_support/feature_support.dart';

import '../restaurant_part.dart';

/// Loads the support feature's per-user data on sign-in.
final class RestaurantSupportPart extends RestaurantPart {
  const RestaurantSupportPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<SupportFeature>()?.loadFor(uid);
  }
}
