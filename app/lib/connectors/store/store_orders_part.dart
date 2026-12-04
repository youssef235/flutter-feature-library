import 'package:feature_store_orders/feature_store_orders.dart';

import '../store_part.dart';

/// Loads the orders data of the signed-in user.
final class StoreOrdersPart extends StorePart {
  const StoreOrdersPart();

  @override
  String? get featureId => 'store_orders';

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StoreOrdersFeature>()?.loadFor(uid);
  }
}
