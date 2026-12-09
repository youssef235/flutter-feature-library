import 'package:feature_store_cart/feature_store_cart.dart';

import '../store_part.dart';

/// Loads the cart data of the signed-in user, and tells the cart who that
/// user is before its screen ever opens: a catalog «أضف للسلة» can arrive
/// first, and the cart used to drop it and then show an empty cart.
final class StoreCartPart extends StorePart {
  const StoreCartPart();

  @override
  String? get featureId => 'store_cart';

  @override
  void mount(StoreWiring w) {
    w.feature<StoreCartFeature>()?.userIdProvider = w.sessionUserId;
  }

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StoreCartFeature>()?.loadFor(uid);
  }

  /// The catalog's entry route is the store home, whose header carries the
  /// cart count. Read the cart with it: on a cold start nothing had read the
  /// cart yet, so the badge showed no number while the server cart still held
  /// a line, and a refresh read as a lost cart.
  @override
  void ensureEntryLoaded(StoreWiring w) {
    final cart = w.feature<StoreCartFeature>();
    final uid = w.sessionUserId();
    if (cart == null || uid == null) return;
    final state = cart.cubit.state;
    // Already this user's cart: the badge is right and a second read would
    // only cost the home a request every time it opens.
    if (state.status == StoreCartStatus.ready && state.userId == uid) return;
    cart.loadFor(uid);
  }
}
