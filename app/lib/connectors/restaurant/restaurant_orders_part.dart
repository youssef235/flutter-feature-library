import 'package:feature_orders/feature_orders.dart';
import 'package:feature_rating/feature_rating.dart';

import '../restaurant_part.dart';

/// Loads the user's orders, shows the confirmation screen when an order is
/// placed, and opens the rating form for a delivered order.
final class RestaurantOrdersPart extends RestaurantPart {
  const RestaurantOrdersPart();

  @override
  void mount(RestaurantWiring w) {
    w.eventBus.on<OrderPlaced>().listen((_) {
      w.navigator()?.pushNamed(OrdersFeature.confirmRoute);
    });
    // «قيم» on a delivered order: hand the order to the rating feature, which
    // the orders feature never imports.
    // A submitted rating is written on the backend, so the history is
    // re-read and the card stops offering «قيم» for that order.
    w.eventBus.on<OrderRated>().listen((_) {
      w.feature<OrdersFeature>()?.reload();
    });
    w.eventBus.on<OrderRateRequested>().listen((event) {
      final order = event.order;
      w.feature<RatingFeature>()?.startRating(
        RatingContext(
          orderId: order.id,
          restaurantName: order.restaurantName,
          orderNumberLabel: _arabicDigits('#${order.id}'),
          deliveredLabel: order.placedLabel,
          courierName: order.courier?.name,
        ),
      );
    });
  }

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<OrdersFeature>()?.loadFor(uid);
  }
}

/// Western digits -> Arabic-Indic, the way the order card numbers itself.
String _arabicDigits(String value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}
