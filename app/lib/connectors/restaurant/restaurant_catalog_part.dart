import 'package:feature_catalog/feature_catalog.dart';

import '../restaurant_part.dart';

/// The menu loads its restaurant when its entry route opens without content
/// (initial or failed) and a restaurant id is known.
final class RestaurantCatalogPart extends RestaurantPart {
  const RestaurantCatalogPart();

  @override
  void ensureEntryLoaded(RestaurantWiring w) {
    final catalog = w.feature<CatalogFeature>();
    if (catalog == null) return;
    final s = catalog.cubit.state.status;
    if ((s == CatalogStatus.initial || s == CatalogStatus.failure) &&
        w.restaurantId.isNotEmpty) {
      catalog.loadRestaurant(w.restaurantId);
    }
  }
}
