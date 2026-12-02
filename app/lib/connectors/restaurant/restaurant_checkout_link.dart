import 'package:feature_cart/feature_cart.dart';
import 'package:feature_orders/feature_orders.dart';

import '../restaurant_part.dart';

/// Joins the cart and the orders: orders never imports the cart, so the host
/// snapshots the cart on checkout and opens the checkout screen.
final class RestaurantCheckoutLink extends RestaurantPart {
  const RestaurantCheckoutLink();

  @override
  void mount(RestaurantWiring w) {
    w.eventBus.on<CheckoutRequested>().listen((event) {
      final cart = w.feature<CartFeature>()?.cubit.state.cart;
      if (cart == null || cart.isEmpty) return;
      w.feature<OrdersFeature>()?.onCheckoutRequested(
        CheckoutCart(
          restaurantName: w.restaurantName,
          lines: [
            for (final entry in cart.entries)
              OrderLine(
                itemName: entry.itemName,
                quantity: entry.quantity,
                customization: entry.customizationSummary.isEmpty
                    ? null
                    : entry.customizationSummary,
                unitPrice: entry.unitPrice,
              ),
          ],
          subtotal: cart.subtotal,
          couponCode: cart.coupon?.code,
          discount: cart.discount,
          serviceFee: cart.serviceFee,
        ),
      );
      w.navigator()?.pushNamed(OrdersFeature.checkoutRoute);
    });
  }
}
