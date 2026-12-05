import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  StoreAdminOrder order(String n, double total, StoreOrderStatus s) =>
      StoreAdminOrder(orderId: n, number: n, status: s, total: total);

  test('activeRevenue counts every order except canceled ones', () {
    final orders = [
      order('SO-1', 55, StoreOrderStatus.delivered),
      order('SO-2', 100, StoreOrderStatus.canceled),
      order('SO-3', 45, StoreOrderStatus.preparing),
      order('SO-4', 20, StoreOrderStatus.onTheWay),
    ];
    expect(activeRevenue(orders), 120);
  });

  test('activeRevenue is zero when every order is canceled', () {
    expect(
      activeRevenue([
        order('SO-1', 100, StoreOrderStatus.canceled),
        order('SO-2', 45, StoreOrderStatus.canceled),
      ]),
      0,
    );
  });
}
