import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

CheckoutDraft _draft({DeliverySpeed speed = DeliverySpeed.fast, String? address}) =>
    CheckoutDraft(
      cart: const CheckoutCart(restaurantName: 'مطعم الاختبار', lines: [], subtotal: 65),
      speed: speed,
      addressLabel: address,
    );

void main() {
  test('delivery needs an address before the order can be confirmed', () {
    expect(_draft().canConfirm, isFalse);
    expect(_draft(address: 'عنوان تجربة').canConfirm, isTrue);
  });

  test('pickup needs no address', () {
    expect(_draft(speed: DeliverySpeed.pickup).canConfirm, isTrue);
  });
}
