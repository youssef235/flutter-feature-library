import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrdersConfig', () {
    test('defaults match module.yaml', () {
      const config = OrdersConfig();
      expect(config.pickupEnabled, isTrue);
      expect(config.notesEnabled, isTrue);
    });

    test('fromMap parses declared values', () {
      final config = OrdersConfig.fromMap(const {
        'pickup': 'disabled',
        'notes': 'disabled',
      });
      expect(config.pickupEnabled, isFalse);
      expect(config.notesEnabled, isFalse);
    });

    test('fromMap rejects undeclared values', () {
      expect(
        () => OrdersConfig.fromMap(const {'pickup': 'maybe'}),
        throwsArgumentError,
      );
    });
  });
}
