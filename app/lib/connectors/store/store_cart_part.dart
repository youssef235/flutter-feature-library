import 'package:feature_store_cart/feature_store_cart.dart';

import '../store_part.dart';

/// Loads the cart data of the signed-in user.
final class StoreCartPart extends StorePart {
  const StoreCartPart();

  @override
  String? get featureId => 'store_cart';

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StoreCartFeature>()?.loadFor(uid);
  }
}
