import '../entities/order.dart';

/// Per-user order persistence.
abstract interface class OrdersRepository {
  /// Places an order; the server assigns the number, status and time.
  Future<Order> place({
    required String userId,
    required String restaurantName,
    required List<OrderLine> lines,
    required double total,
    required String paymentLabel,
    required String addressLabel,
    String? notes,
  });

  /// Newest first.
  Future<List<Order>> myOrders(String userId);
}

/// Domain failure for the orders feature; [message] is user-presentable.
final class OrdersException implements Exception {
  const OrdersException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'OrdersException($code): $message';
}
