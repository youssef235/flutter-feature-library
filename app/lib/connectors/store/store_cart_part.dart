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
}
