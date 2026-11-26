/// One dish line on an order: "برجر كلاسيك ×٢".
final class OrderLine {
  const OrderLine({required this.itemName, required this.quantity});

  final String itemName;
  final int quantity;

  String get label =>
      quantity > 1 ? '$itemName ×$quantity' : itemName;

  @override
  bool operator ==(Object other) =>
      other is OrderLine &&
      other.itemName == itemName &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(itemName, quantity);
}

/// Lifecycle shown on the orders screen: جارية then سابقة.
enum OrderStatus {
  confirmed('تم التأكيد', true),
  onTheWay('في الطريق', true),
  delivered('اتسلّم', false),
  cancelled('ملغي', false);

  const OrderStatus(this.arabicLabel, this.isOngoing);

  final String arabicLabel;
  final bool isOngoing;

  static OrderStatus parse(String value) => switch (value) {
        'CONFIRMED' => OrderStatus.confirmed,
        'ON_THE_WAY' => OrderStatus.onTheWay,
        'DELIVERED' => OrderStatus.delivered,
        'CANCELLED' => OrderStatus.cancelled,
        _ => throw ArgumentError.value(value, 'status', 'Unknown order status.'),
      };
}

/// A placed order. The server owns the number, status and timestamps.
final class Order {
  const Order({
    required this.id,
    required this.restaurantName,
    required this.lines,
    required this.status,
    required this.total,
    required this.paymentLabel,
    required this.addressLabel,
    this.notes,
    required this.placedAt,
  });

  final int id;
  final String restaurantName;
  final List<OrderLine> lines;
  final OrderStatus status;
  final double total;
  final String paymentLabel;
  final String addressLabel;
  final String? notes;
  final DateTime placedAt;

  /// Display form from the designs: #١٠٤٣.
  String get orderNumber => '#$id';

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// The card summary line: "برجر كلاسيك ×٢، شاورما عربي".
  String get itemsSummary => lines.map((line) => line.label).join('، ');

  @override
  bool operator ==(Object other) => other is Order && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
