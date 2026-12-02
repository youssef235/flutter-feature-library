import 'package:feature_rating/feature_rating.dart';

import '../restaurant_part.dart';

/// Loads the rating feature's per-user data on sign-in.
final class RestaurantRatingPart extends RestaurantPart {
  const RestaurantRatingPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<RatingFeature>()?.loadFor(uid);
  }
}
