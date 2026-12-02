import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';

import '../store_part.dart';

/// Joins the catalog and the favorites: the catalog's heart asks, the
/// favorites feature persists, and the real set of hearted ids flows back.
final class StoreHeartsLink extends StorePart {
  const StoreHeartsLink();

  @override
  void mount(StoreWiring w) {
    final catalog = w.feature<StoreCatalogFeature>();
    final favs = w.feature<StoreFavoritesFeature>();
    if (favs == null || catalog == null) return;
    Set<String> hearted() => {
      for (final f in favs.cubit.state.favorites) f.productId,
    };
    favs.cubit.stream.listen((s) {
      catalog.cubit.setFavoriteIds({for (final f in s.favorites) f.productId});
    });
    w.eventBus.on<StoreFavoriteToggleRequested>().listen((e) async {
      final uid = w.sessionUserId();
      if (uid == null) {
        catalog.cubit.setFavoriteIds(hearted());
        return;
      }
      if (e.favorite) {
        final ok = await favs.cubit.add(
          uid,
          productId: e.productId,
          name: e.productName,
          price: e.price,
          rating: e.rating,
        );
        if (!ok) catalog.cubit.setFavoriteIds(hearted());
      } else {
        await favs.cubit.remove(uid, e.productId);
        catalog.cubit.setFavoriteIds(hearted());
      }
    });
  }
}
