import 'package:app_core/app_core.dart';

import 'domain/entities/order.dart';

/// Emitted when an order is placed successfully. The host clears the
/// cart and navigates to the confirmation screen; the orders feature
/// never imports the cart.
final class OrderPlaced extends AppEvent {
  const OrderPlaced({required this.order});

  final Order order;
}
