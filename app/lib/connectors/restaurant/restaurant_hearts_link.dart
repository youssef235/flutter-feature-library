import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_favorites/feature_favorites.dart';

import '../restaurant_part.dart';

/// Joins the menu and the favorites: a dish's heart asks, the favorites
/// feature persists, and the real set of hearted ids flows back to the
/// catalog. Neither feature imports the other (rule 11).
final class RestaurantHeartsLink extends RestaurantPart {
  const RestaurantHeartsLink();

  @override
  void mount(RestaurantWiring w) {
    final catalog = w.feature<CatalogFeature>();
    final favs = w.feature<FavoritesFeature>();
    if (favs == null || catalog == null) return;

    Set<String> hearted() => {
      for (final f in favs.cubit.state.items) f.itemId,
    };

    favs.cubit.stream.listen((s) {
      catalog.cubit.setFavoriteIds({for (final f in s.items) f.itemId});
    });

    w.eventBus.on<FavoriteToggleRequested>().listen((e) async {
      final uid = w.sessionUserId();
      if (uid == null) {
        catalog.cubit.setFavoriteIds(hearted());
        return;
      }
      if (e.favorite) {
        await favs.onDishFavorited(
          itemId: e.itemId,
          itemName: e.itemName,
          price: e.price,
          rating: e.rating,
        );
      } else {
        await favs.cubit.remove(e.itemId);
      }
      // The favorites feature owns the truth: whatever it ends up with is
      // what the hearts show.
      catalog.cubit.setFavoriteIds(hearted());
    });
  }
}
