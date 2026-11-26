import '../../domain/entities/order.dart';

/// Wire shape of `/api/v1/orders/{userId}`, mirrored field-for-field
/// with the backend's OrderResponse (camelCase).
final class OrderDto {
  const OrderDto._(this.order);

  final Order order;

  factory OrderDto.fromJson(Map<String, dynamic> json) => OrderDto._(Order(
        id: json['id'] as int,
        restaurantName: json['restaurantName'] as String,
        lines: [
          for (final l in json['lines'] as List<dynamic>)
            OrderLine(
              itemName: (l as Map<String, dynamic>)['itemName'] as String,
              quantity: l['quantity'] as int,
            ),
        ],
        status: OrderStatus.parse(json['status'] as String),
        total: (json['total'] as num).toDouble(),
        paymentLabel: json['paymentLabel'] as String,
        addressLabel: json['addressLabel'] as String,
        notes: json['notes'] as String?,
        placedAt: DateTime.parse(json['placedAt'] as String),
      ));

  static List<Order> listFromEnvelope(Map<String, dynamic> json) => [
        for (final o in json['orders'] as List<dynamic>)
          OrderDto.fromJson(o as Map<String, dynamic>).order,
      ];
}
