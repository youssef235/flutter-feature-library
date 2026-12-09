import 'order.dart';

/// Delivery speed options from the design (r6), each with its fee.
enum DeliverySpeed {
  fast('سريع', 'من ٢٥ لـ ٣٥ دقيقة', 15),
  normal('عادي', 'من ٤٥ لـ ٦٠ دقيقة', 8),
  pickup('استلام من الفرع', '١٥ دقيقة', 0);

  const DeliverySpeed(this.label, this.timeLabel, this.fee);

  final String label;
  final String timeLabel;
  final double fee;
}

/// The cart snapshot the host hands the orders feature when checkout
/// starts. The orders feature never imports the cart; this is its own
/// incoming contract type.
final class CheckoutCart {
  const CheckoutCart({
    required this.restaurantName,
    required this.lines,
    required this.subtotal,
    this.couponCode,
    this.discount = 0,
    this.serviceFee = 5,
  });

  final String restaurantName;
  final List<OrderLine> lines;
  final double subtotal;
  final String? couponCode;
  final double discount;
  final double serviceFee;
}

/// The in-progress checkout: cart snapshot + the user's choices. All
/// totals live here, never in widgets (rule 12).
final class CheckoutDraft {
  const CheckoutDraft({
    required this.cart,
    this.speed = DeliverySpeed.fast,
    this.paymentLabel = defaultPaymentLabel,
    this.addressLabel,
    this.notes = '',
  });

  final CheckoutCart cart;
  final DeliverySpeed speed;
  final String paymentLabel;

  /// The user's delivery address, supplied by the host from the addresses
  /// feature. Null until the user has one: checkout cannot be confirmed.
  final String? addressLabel;
  final String notes;

  /// Cash on delivery is the only payment method until a provider exists.
  static const String defaultPaymentLabel = 'الدفع عند الاستلام';

  /// Pickup needs no address: the customer collects the order themselves.
  bool get canConfirm =>
      speed == DeliverySpeed.pickup ||
      (addressLabel != null && addressLabel!.isNotEmpty);

  double get total =>
      cart.subtotal - cart.discount + speed.fee + cart.serviceFee;

  CheckoutDraft copyWith({DeliverySpeed? speed, String? notes}) =>
      CheckoutDraft(
        cart: cart,
        speed: speed ?? this.speed,
        paymentLabel: paymentLabel,
        addressLabel: addressLabel,
        notes: notes ?? this.notes,
      );
}
