import '../../domain/entities/order.dart';

/// Wire shape of `/api/v1/orders/{userId}`, mirrored field-for-field
/// with the backend's OrderResponse (camelCase).
final class OrderDto {
  const OrderDto._(this.order);

  final Order order;

  factory OrderDto.fromJson(Map<String, dynamic> json) => OrderDto._(
    Order(
      id: (json['id'] as num).toInt(),
      restaurantName: json['restaurantName'] as String? ?? '',
      lines: [
        for (final l in json['lines'] as List<dynamic>? ?? const [])
          OrderLine(
            itemName: (l as Map<String, dynamic>)['itemName'] as String? ?? '',
            quantity: (l['quantity'] as num?)?.toInt() ?? 1,
            customization: l['customization'] as String?,
            unitPrice: (l['unitPrice'] as num?)?.toDouble() ?? 0,
          ),
      ],
      status: OrderStatus.parse(json['status'] as String? ?? ''),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      serviceFee: (json['serviceFee'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      couponCode: json['couponCode'] as String?,
      paymentLabel: json['paymentLabel'] as String? ?? '',
      addressLabel: json['addressLabel'] as String? ?? '',
      notes: json['notes'] as String?,
      placedAt:
          DateTime.tryParse(json['placedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      placedLabel: json['placedLabel'] as String? ?? '',
      steps: [
        for (final s in json['steps'] as List<dynamic>? ?? const [])
          TrackingStep(
            label: (s as Map<String, dynamic>)['label'] as String? ?? '',
            timeLabel: s['timeLabel'] as String? ?? '',
            state: TrackingStep.parseState(s['state'] as String? ?? ''),
          ),
      ],
      courier: json['courier'] == null
          ? null
          : _courierFromJson(json['courier'] as Map<String, dynamic>),
    ),
  );

  static Courier _courierFromJson(Map<String, dynamic> json) => Courier(
    name: json['name'] as String,
    rating: (json['rating'] as num).toDouble(),
    vehicleLabel: json['vehicleLabel'] as String,
  );

  static List<Order> listFromEnvelope(Map<String, dynamic> json) => [
    for (final o in json['orders'] as List<dynamic>)
      OrderDto.fromJson(o as Map<String, dynamic>).order,
  ];
}
