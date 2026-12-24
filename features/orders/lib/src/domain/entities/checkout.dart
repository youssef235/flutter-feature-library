import '../../orders_strings.dart';

import 'order.dart';

/// Delivery speed options from the design (r6). They set the window only:
/// the delivery price is the chosen city's price, never the speed's.
enum DeliverySpeed {
  fast,
  normal,
  pickup;

  /// The speed's name, in the app's own language.
  String get label {
    final t = OrdersStrings.forAppLanguage;
    return switch (this) {
      DeliverySpeed.fast => t.speedFast,
      DeliverySpeed.normal => t.speedNormal,
      DeliverySpeed.pickup => t.speedPickup,
    };
  }

  /// The window it promises, in the app's own language.
  String get timeLabel {
    final t = OrdersStrings.forAppLanguage;
    return switch (this) {
      DeliverySpeed.fast => t.speedFastEta,
      DeliverySpeed.normal => t.speedNormalEta,
      DeliverySpeed.pickup => t.speedPickupEta,
    };
  }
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
    this.deliveryFee = 0,
    this.serviceFee = 5,
  });

  final String restaurantName;
  final List<OrderLine> lines;
  final double subtotal;
  final String? couponCode;
  final double discount;

  /// The chosen delivery city's price; 0 for pickup and for an app that has
  /// no delivery cities yet.
  final double deliveryFee;
  final double serviceFee;
}

/// The in-progress checkout: cart snapshot + the user's choices. All
/// totals live here, never in widgets (rule 12).
final class CheckoutDraft {
  const CheckoutDraft({
    required this.cart,
    this.speed = DeliverySpeed.fast,
    String? paymentLabel,
    this.addressLabel,
    this.notes = '',
  }) : _paymentLabel = paymentLabel;

  final CheckoutCart cart;
  final DeliverySpeed speed;

  /// Null reads the app's own default at build time.
  final String? _paymentLabel;

  String get paymentLabel =>
      _paymentLabel ?? OrdersStrings.forAppLanguage.paymentCash;

  /// The user's delivery address, supplied by the host from the addresses
  /// feature. Null until the user has one: checkout cannot be confirmed.
  final String? addressLabel;
  final String notes;

  /// Cash on delivery is the only payment method until a provider exists.
  static String get defaultPaymentLabel =>
      OrdersStrings.forAppLanguage.cashOnDelivery;

  /// Pickup needs no address: the customer collects the order themselves.
  bool get canConfirm =>
      speed == DeliverySpeed.pickup ||
      (addressLabel != null && addressLabel!.isNotEmpty);

  /// What delivery costs here: the chosen city's price, and zero for pickup.
  double get deliveryFee =>
      speed == DeliverySpeed.pickup ? 0 : cart.deliveryFee;

  double get total =>
      cart.subtotal - cart.discount + deliveryFee + cart.serviceFee;

  CheckoutDraft copyWith({DeliverySpeed? speed, String? notes}) =>
      CheckoutDraft(
        cart: cart,
        speed: speed ?? this.speed,
        paymentLabel: paymentLabel,
        addressLabel: addressLabel,
        notes: notes ?? this.notes,
      );
}
