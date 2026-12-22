import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:material_ui/material_ui.dart';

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
    // The heart appears only now: a store with no favourites screen shows no
    // heart at all, instead of one that saves into a list nobody can open.
    catalog.cubit.canFavorite = true;
    // The heart can only be kept for a signed-in customer: the catalog says
    // so out loud instead of flipping and reverting under the finger.
    catalog.cubit.setSignedIn(w.sessionUserId() != null);
    Set<String> hearted() => {
      for (final f in favs.cubit.state.favorites) f.productId,
    };
    favs.cubit.stream.listen((s) {
      catalog.cubit.setFavoriteIds({for (final f in s.favorites) f.productId});
    });
    // A heart the server refused must say so: measured on the live store, the
    // preview carries a user id but its calls come back 401, so the heart
    // flipped and went back with nothing said - a button that does nothing.
    void say(String message) {
      final context = w.navigator()?.context;
      if (context == null) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    w.eventBus.on<StoreFavoriteToggleRequested>().listen((e) async {
      final uid = w.sessionUserId();
      catalog.cubit.setSignedIn(uid != null);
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
        if (!ok) {
          catalog.cubit.setFavoriteIds(hearted());
          // The server said the app has no favourites (403 FEATURE_NOT_ENABLED):
          // the heart disappears for the rest of the session instead of
          // swallowing the refusal. Measured on the pharmacy template: a heart
          // that was tapped twice and did nothing at all.
          if (favs.cubit.state.lastFailureCode == 'feature_disabled') {
            catalog.cubit.hideFavorite();
          } else {
            say('مقدرناش نحفظ المفضلة، جرّب تاني');
          }
        }
      } else {
        await favs.cubit.remove(uid, e.productId);
        catalog.cubit.setFavoriteIds(hearted());
      }
    });
  }
}
