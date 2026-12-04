import 'package:feature_store_favorites/feature_store_favorites.dart';

import '../store_part.dart';

/// Loads the favorites data of the signed-in user.
final class StoreFavoritesPart extends StorePart {
  const StoreFavoritesPart();

  @override
  String? get featureId => 'store_favorites';

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StoreFavoritesFeature>()?.loadFor(uid);
  }
}
