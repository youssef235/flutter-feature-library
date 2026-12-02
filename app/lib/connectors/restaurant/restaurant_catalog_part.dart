import 'package:feature_catalog/feature_catalog.dart';

import '../restaurant_part.dart';

/// The menu loads its restaurant when its entry route opens without content
/// (initial or failed). An empty restaurant id means the server picks the
/// restaurant from the token.
final class RestaurantCatalogPart extends RestaurantPart {
  const RestaurantCatalogPart();

  @override
  void ensureEntryLoaded(RestaurantWiring w) {
    final catalog = w.feature<CatalogFeature>();
    if (catalog == null) return;
    final s = catalog.cubit.state.status;
    if (s == CatalogStatus.initial || s == CatalogStatus.failure) {
      catalog.loadRestaurant(w.restaurantId);
    }
  }
}
