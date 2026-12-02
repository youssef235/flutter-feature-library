import 'package:feature_favorites/feature_favorites.dart';

import '../restaurant_part.dart';

/// Loads the favorites feature's per-user data on sign-in.
final class RestaurantFavoritesPart extends RestaurantPart {
  const RestaurantFavoritesPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<FavoritesFeature>()?.loadFor(uid);
  }
}
