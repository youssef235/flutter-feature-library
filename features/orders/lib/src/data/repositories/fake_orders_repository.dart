import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';

/// In-memory orders for offline runs and tests. Order numbers start at
/// the design's #١٠٤٣ and count up. The fake does the same math the
/// server does (subtotal from lines, total with fees) so tests exercise
/// the real contract. Zero-latency fakes keep the harness deterministic.
final class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository();

  /// A fake seeded with the preview's demo history: three ongoing orders and
  /// two past ones, each a different restaurant, number and total. Tests use
  /// the plain constructor and keep their own empty history.
  FakeOrdersRepository.demo() : _demo = true;

  bool _demo = false;

  final Map<String, List<Order>> _orders = {};
  int _nextId = 1043;

  List<Order> _demoOrders() {
    OrderLine line(String name, int qty, double price) =>
        OrderLine(itemName: name, quantity: qty, unitPrice: price);
    Order build({
      required int id,
      required String restaurant,
      required String placedLabel,
      required OrderStatus status,
      required List<OrderLine> lines,
      required double deliveryFee,
      required double serviceFee,
      required String address,
    }) {
      final subtotal = lines.fold(0.0, (sum, l) => sum + l.lineTotal);
      return Order(
        id: id,
        restaurantName: restaurant,
        lines: List.unmodifiable(lines),
        status: status,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        serviceFee: serviceFee,
        total: subtotal + deliveryFee + serviceFee,
        paymentLabel: 'الدفع عند الاستلام',
        addressLabel: address,
        placedAt: DateTime.now().toUtc(),
        placedLabel: placedLabel,
      );
    }

    return [
      build(
        id: 1048,
        restaurant: 'كشري التحرير',
        placedLabel: 'النهاردة، ٩:١٢ م',
        status: OrderStatus.onTheWay,
        lines: [line('كشري وسط', 2, 45), line('سلطة', 1, 15)],
        deliveryFee: 15,
        serviceFee: 5,
        address: 'المنزل — ١٢ شارع ٩، المعادي، القاهرة',
      ),
      build(
        id: 1047,
        restaurant: 'مطعم الشرق',
        placedLabel: 'النهاردة، ٨:٤٠ م',
        status: OrderStatus.preparing,
        lines: [line('برجر كلاسيك', 2, 125), line('بطاطس بالجبنة', 1, 80)],
        deliveryFee: 15,
        serviceFee: 5,
        address: 'المنزل — ١٢ شارع ٩، المعادي، القاهرة',
      ),
      build(
        id: 1046,
        restaurant: 'بيتزا المعادي',
        placedLabel: 'امبارح، ١٠:٠٥ م',
        status: OrderStatus.preparing,
        lines: [line('بيتزا مارجريتا', 1, 180), line('بيبسي', 1, 25)],
        deliveryFee: 20,
        serviceFee: 5,
        address: 'المنزل — ١٢ شارع ٩، المعادي، القاهرة',
      ),
      build(
        id: 1045,
        restaurant: 'فول وطعمية الجيزة',
        placedLabel: 'الجمعة ٢٨ نوفمبر، ٨:١٥ ص',
        status: OrderStatus.delivered,
        lines: [line('فول بزيت', 2, 25), line('طعمية', 4, 6)],
        deliveryFee: 12,
        serviceFee: 5,
        address: 'المنزل — ١٢ شارع ٩، المعادي، القاهرة',
      ),
      build(
        id: 1044,
        restaurant: 'مطعم الشرق',
        placedLabel: 'الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م',
        status: OrderStatus.cancelled,
        lines: [line('شاورما فراخ', 1, 95)],
        deliveryFee: 15,
        serviceFee: 5,
        address: 'المنزل — ١٢ شارع ٩، المعادي، القاهرة',
      ),
    ];
  }

  @override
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
  }) {
    if (lines.isEmpty) {
      throw const OrdersException(
        'invalid_input',
        'الطلب لازم يكون فيه صنف واحد على الأقل.',
      );
    }
    final subtotal = lines.fold(0.0, (sum, line) => sum + line.lineTotal);
    final order = Order(
      id: _nextId++,
      restaurantName: restaurantName,
      lines: List.unmodifiable(lines),
      status: OrderStatus.preparing,
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      serviceFee: serviceFee,
      total: subtotal - discount + deliveryFee + serviceFee,
      couponCode: couponCode,
      paymentLabel: paymentLabel,
      addressLabel: addressLabel,
      notes: notes,
      placedAt: DateTime.now().toUtc(),
    );
    _orders.putIfAbsent(userId, () => []).insert(0, order);
    return Future.value(order);
  }

  @override
  Future<List<Order>> myOrders(String userId) {
    if (_demo && (_orders[userId] ?? const <Order>[]).isEmpty) {
      _orders[userId] = _demoOrders();
    }
    return Future.value(
      List.unmodifiable(_orders[userId] ?? const <Order>[]),
    );
  }
}
