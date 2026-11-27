import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = StoreCartConfig();
    expect(config.freeShippingThreshold, 5000);
  });

  test('copyWith overrides the threshold', () {
    const config = StoreCartConfig();
    expect(
      config.copyWith(freeShippingThreshold: 3000).freeShippingThreshold,
      3000,
    );
  });
}
