import 'package:app_core/app_core.dart';

import '../../orders_strings.dart';

/// One dish line on an order: "برجر كلاسيك ×٢ وسط + جبنة زيادة".
final class OrderLine {
  const OrderLine({
    required this.itemName,
    required this.quantity,
    this.customization,
    this.unitPrice = 0,
  });

  final String itemName;
  final int quantity;

  /// The customization summary from the cart: "وسط + جبنة زيادة + بيكون".
  final String? customization;
  final double unitPrice;

  double get lineTotal => unitPrice * quantity;

  /// The dish's name is the server's words, so its digits follow the app's
  /// language; the quantity is the app's own count.
  String get label {
    final name = AppMoney.serverText(itemName);
    return quantity > 1 ? '$name ×${AppMoney.digits('$quantity')}' : name;
  }

  @override
  bool operator ==(Object other) =>
      other is OrderLine &&
      other.itemName == itemName &&
      other.quantity == quantity &&
      other.customization == customization &&
      other.unitPrice == unitPrice;

  @override
  int get hashCode => Object.hash(itemName, quantity, customization, unitPrice);
}

/// Lifecycle shown on the orders screen: جارية then سابقة.
enum OrderStatus {
  preparing(true),
  onTheWay(true),
  delivered(false),
  cancelled(false);

  const OrderStatus(this.isOngoing);

  final bool isOngoing;

  /// The word on the card, in the app's own language.
  String get label {
    final t = OrdersStrings.forAppLanguage;
    return switch (this) {
      OrderStatus.preparing => t.statusPreparing,
      OrderStatus.onTheWay => t.statusOnTheWay,
      OrderStatus.delivered => t.statusDelivered,
      OrderStatus.cancelled => t.statusCancelled,
    };
  }

  static OrderStatus parse(String value) => switch (value) {
    // The restaurant backend says CONFIRMED for an order it accepted and is
    // preparing; the app shows it as preparing.
    'CONFIRMED' || 'PREPARING' => OrderStatus.preparing,
    'ON_THE_WAY' => OrderStatus.onTheWay,
    'DELIVERED' => OrderStatus.delivered,
    'CANCELLED' => OrderStatus.cancelled,
    _ => throw ArgumentError.value(value, 'status', 'Unknown order status.'),
  };
}

/// One row of the tracking timeline (design r10).
enum TrackingStepState { done, current, upcoming }

final class TrackingStep {
  const TrackingStep({
    required this.label,
    required this.timeLabel,
    required this.state,
  });

  final String label;
  final String timeLabel;
  final TrackingStepState state;

  static TrackingStepState parseState(String value) => switch (value) {
    'DONE' => TrackingStepState.done,
    'CURRENT' => TrackingStepState.current,
    'UPCOMING' => TrackingStepState.upcoming,
    _ => throw ArgumentError.value(value, 'state', 'Unknown step state.'),
  };

  @override
  bool operator ==(Object other) =>
      other is TrackingStep &&
      other.label == label &&
      other.timeLabel == timeLabel &&
      other.state == state;

  @override
  int get hashCode => Object.hash(label, timeLabel, state);
}

/// The courier card on the tracking screen (design r10).
final class Courier {
  const Courier({
    required this.name,
    required this.rating,
    required this.vehicleLabel,
  });

  final String name;
  final double rating;
  final String vehicleLabel;

  @override
  bool operator ==(Object other) =>
      other is Courier &&
      other.name == name &&
      other.rating == rating &&
      other.vehicleLabel == vehicleLabel;

  @override
  int get hashCode => Object.hash(name, rating, vehicleLabel);
}

/// A placed order. The server owns the number, status, timestamps and
/// every total; labels arrive ready to render (rule 12).
final class Order {
  const Order({
    required this.id,
    required this.restaurantName,
    required this.lines,
    required this.status,
    this.subtotal = 0,
    this.discount = 0,
    this.deliveryFee = 0,
    this.serviceFee = 0,
    required this.total,
    this.couponCode,
    required this.paymentLabel,
    required this.addressLabel,
    this.notes,
    required this.placedAt,
    this.placedLabel = '',
    this.steps = const [],
    this.courier,
  });

  final int id;
  final String restaurantName;
  final List<OrderLine> lines;
  final OrderStatus status;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double serviceFee;
  final double total;
  final String? couponCode;
  final String paymentLabel;
  final String addressLabel;
  final String? notes;
  final DateTime placedAt;

  /// "الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م" from the server.
  final String placedLabel;

  /// The r10 timeline; empty for a cancelled order.
  final List<TrackingStep> steps;

  /// Present only while the courier is on the way.
  final Courier? courier;

  /// Display form from the designs: #١٠٤٣ in Arabic, #1043 in English.
  ///
  /// The digits were written out here, so an English app still printed an
  /// Arabic number. They come from [AppMoney] now, like every other number.
  String get orderNumber => '#${AppMoney.digits('$id')}';

  /// Delivery and service grouped like the design's totals card.
  double get deliveryAndService => deliveryFee + serviceFee;

  /// The customer collects from the branch: the receipt and the tracking
  /// talk about pickup, not about a courier.
  bool get isPickup => addressLabel == OrdersStrings.forAppLanguage.speedPickup;

  /// The steps the tracking screen shows. A pickup order ends at the branch,
  /// so the courier leg and the delivery ETA never appear.
  List<TrackingStep> get visibleSteps {
    if (!isPickup || steps.length < 2) return steps;
    final last = steps.last;
    return [
      steps.first,
      TrackingStep(
        label: OrdersStrings.forAppLanguage.readyPickup,
        timeLabel: last.state == TrackingStepState.done ? last.timeLabel : '',
        state: last.state,
      ),
    ];
  }

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// The card summary line: "برجر كلاسيك ×٢، شاورما عربي".
  String get itemsSummary => lines
      .map((line) => line.label)
      .join(OrdersStrings.forAppLanguage.itemsJoin);

  @override
  bool operator ==(Object other) => other is Order && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
