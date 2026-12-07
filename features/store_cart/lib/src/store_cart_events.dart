import 'package:app_core/app_core.dart';

/// Emitted when checkout confirms (s7 تأكيد الطلب). The host or an orders
/// feature picks it up; the cart never imports orders (rule 11).
final class StoreOrderPlaced extends AppEvent {
  const StoreOrderPlaced({
    required this.orderNumber,
    required this.itemCount,
    required this.total,
    required this.shippingLabel,
    required this.addressLabel,
    this.etaLabel = '',
  });

  final String orderNumber;
  final int itemCount;
  final double total;
  final String shippingLabel;
  final String addressLabel;

  /// The shipping method's own delivery estimate, e.g. «٢ لـ ٤ أيام عمل».
  /// Empty when the cart has no estimate to show.
  final String etaLabel;
}

/// Emitted when the user taps تأكيد الطلب (s7). The host decides what
/// happens next: with a payment feature mounted it opens the payment screen
/// with this total and places the order after the payment reads PAID; with
/// none mounted it calls confirmOrder() straight away.
final class StoreCheckoutStarted extends AppEvent {
  const StoreCheckoutStarted(this.total);

  /// The cart's total, in the app's currency.
  final double total;
}
