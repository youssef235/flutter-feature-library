import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CartConfig', () {
    test('defaults match module.yaml', () {
      const config = CartConfig();
      expect(config.couponsEnabled, isTrue);
      expect(config.serviceFee, 5);
      // No delivery price in the code: it is the chosen city's price, and 0
      // until the app defines delivery cities.
      expect(config.deliveryFee, 0);
    });

    test('the delivery price is the one the host passes in', () {
      const config = CartConfig(deliveryFee: 45);
      expect(config.deliveryFee, 45);
    });

    test('fromMap parses declared values', () {
      final config = CartConfig.fromMap(const {
        'coupons': 'disabled',
        'service_fee': 'free',
      });
      expect(config.couponsEnabled, isFalse);
      expect(config.serviceFee, 0);
    });

    test('fromMap rejects undeclared values', () {
      expect(
        () => CartConfig.fromMap(const {'coupons': 'sometimes'}),
        throwsArgumentError,
      );
      expect(
        () => CartConfig.fromMap(const {'service_fee': '7'}),
        throwsArgumentError,
      );
    });
  });
}
