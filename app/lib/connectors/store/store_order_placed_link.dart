import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_orders/feature_store_orders.dart';

import '../store_part.dart';

/// Joins the cart and the orders: a placed store order must show up in
/// «طلباتي» right away, so the host reloads the store orders list.
final class StoreOrderPlacedLink extends StorePart {
  const StoreOrderPlacedLink();

  @override
  void mount(StoreWiring w) {
    w.eventBus.on<StoreOrderPlaced>().listen((_) {
      final uid = w.sessionUserId();
      if (uid == null) return;
      w.feature<StoreOrdersFeature>()?.loadFor(uid);
    });
  }
}
