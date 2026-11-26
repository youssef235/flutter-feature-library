import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';

/// In-memory orders for offline runs and tests. Order numbers start at
/// the design's #١٠٤٣ and count up. Zero-latency fakes keep the
/// composition harness deterministic.
final class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository();

  final Map<String, List<Order>> _orders = {};
  int _nextId = 1043;

  @override
  Future<Order> place({
    required String userId,
    required String restaurantName,
    required List<OrderLine> lines,
    required double total,
    required String paymentLabel,
    required String addressLabel,
    String? notes,
  }) {
    if (lines.isEmpty) {
      throw const OrdersException(
          'invalid_input', 'الطلب لازم يكون فيه صنف واحد على الأقل.');
    }
    final order = Order(
      id: _nextId++,
      restaurantName: restaurantName,
      lines: List.unmodifiable(lines),
      status: OrderStatus.confirmed,
      total: total,
      paymentLabel: paymentLabel,
      addressLabel: addressLabel,
      notes: notes,
      placedAt: DateTime.now().toUtc(),
    );
    _orders.putIfAbsent(userId, () => []).insert(0, order);
    return Future.value(order);
  }

  @override
  Future<List<Order>> myOrders(String userId) =>
      Future.value(List.unmodifiable(_orders[userId] ?? const <Order>[]));
}
