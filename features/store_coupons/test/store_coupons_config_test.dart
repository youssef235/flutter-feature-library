import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = StoreCouponsConfig();
    expect(config.historyEnabled, isTrue);
    expect(StoreCouponsConfig.defaults.historyEnabled, isTrue);
  });

  test('copyWith overrides only the given option', () {
    const config = StoreCouponsConfig();
    expect(config.copyWith(historyEnabled: false).historyEnabled, isFalse);
    expect(config.copyWith().historyEnabled, isTrue);
  });
}
