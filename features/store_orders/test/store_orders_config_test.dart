import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = StoreOrdersConfig();
    expect(config.showCanceledTab, isTrue);
    expect(StoreOrdersConfig.defaults.showCanceledTab, isTrue);
  });

  test('copyWith overrides only the given option', () {
    const config = StoreOrdersConfig();
    expect(config.copyWith(showCanceledTab: false).showCanceledTab, isFalse);
    expect(config.copyWith().showCanceledTab, isTrue);
  });
}
