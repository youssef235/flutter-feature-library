import '../entities/order.dart';

/// Per-user order persistence.
abstract interface class OrdersRepository {
  /// Places an order. Lines carry unit prices; the fees go as-is and the
  /// server computes subtotal and total - a client total is never sent.
  Future<Order> place({
    required String userId,
    required String restaurantName,
    required List<OrderLine> lines,
    required double discount,
    required double deliveryFee,
    required double serviceFee,
    String? couponCode,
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
