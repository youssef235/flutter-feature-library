import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:material_ui/material_ui.dart';

import '../store_part.dart';

/// Opens the order confirmation the moment a store order is really placed.
///
/// The cart announces StoreOrderPlaced after the backend answers with the
/// order, so this one listener covers both ways an order can be paid: cash on
/// delivery (placed straight from checkout) and a card (placed after the
/// gateway reads PAID). Before this the order was created and the customer was
/// left on the cart, which read as "زرار تأكيد الطلب مش شغال".
final class StoreOrderConfirmedLink extends StorePart {
  const StoreOrderConfirmedLink();

  /// The route name of the confirmation, so a host can pop back to it.
  static const String routeName = '/store-order-confirmed';

  @override
  void mount(StoreWiring w) {
    w.eventBus.on<StoreOrderPlaced>().listen((event) {
      final nav = w.navigator();
      if (nav == null) return;
      final orders = w.feature<StoreOrdersFeature>();
      nav.push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: routeName),
          builder: (_) => StoreOrderConfirmedScreen(
            // The signed-in customer's own name; the screen drops the name
            // from the greeting when the host has none.
            customerName: (w.customerName?.call() ?? '').trim(),
            orderNumber: event.orderNumber,
            itemCount: event.itemCount,
            total: event.total,
            etaLabel: event.etaLabel.isEmpty
                ? 'هيوصلك إشعار بموعد التوصيل'
                : event.etaLabel,
            courier: event.shippingLabel,
            onTrack: () {
              nav.popUntil((route) => route.isFirst);
              final ordersRoute = orders?.initialRoute;
              if (ordersRoute != null) nav.pushNamed(ordersRoute);
            },
            onContinueShopping: () =>
                nav.popUntil((route) => route.isFirst),
          ),
        ),
      );
    });
  }
}
