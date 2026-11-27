import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = StorePaymentConfig();
    expect(config.installmentsEnabled, isTrue);
    expect(
      config.copyWith(installmentsEnabled: false).installmentsEnabled,
      isFalse,
    );
  });
}
