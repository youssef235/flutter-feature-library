import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults enable cancel; fromMap parses and rejects junk', () {
    expect(const MyBookingsConfig().cancelEnabled, isTrue);
    expect(
        MyBookingsConfig.fromMap(const {'cancel_enabled': 'no'})
            .cancelEnabled,
        isFalse);
    expect(() => MyBookingsConfig.fromMap(const {'cancel_enabled': 'x'}),
        throwsArgumentError);
  });
}
