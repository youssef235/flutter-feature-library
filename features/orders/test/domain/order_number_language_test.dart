import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

Order _order() => Order(
  id: 1043,
  restaurantName: 'مطعم الشرق',
  lines: const [OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
  status: OrderStatus.delivered,
  total: 250,
  paymentLabel: 'الدفع عند الاستلام',
  addressLabel: 'المنزل',
  placedAt: DateTime(2026, 11, 24, 22, 27),
);

void main() {
  test('the order number and the quantity follow the app language', () {
    // The digits were written out in the entity, so an English app printed an
    // Arabic number (#١٠٤٣) and an Arabic quantity (×٢) next to English words.
    addTearDown(AppMoney.reset);

    AppMoney.reset();
    expect(_order().orderNumber, '#١٠٤٣');
    expect(_order().lines.single.label, 'برجر كلاسيك ×٢');

    AppMoney.apply(languageCode: 'en');
    expect(_order().orderNumber, '#1043');
    expect(_order().lines.single.label, 'برجر كلاسيك ×2');
    // The separator between two dishes was the Arabic comma in the English
    // catalogue, so an English summary read «...×2، ...».
    expect(OrdersStrings.en.itemsJoin, ', ');
  });
}
