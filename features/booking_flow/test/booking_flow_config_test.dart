import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults enable the deposit option', () {
    expect(const BookingFlowConfig().depositOptionEnabled, isTrue);
    expect(BookingFlowConfig.fromMap(const {}).depositOptionEnabled, isTrue);
  });

  test('fromMap parses yes/no and rejects junk', () {
    expect(
      BookingFlowConfig.fromMap(const {
        'deposit_option_enabled': 'no',
      }).depositOptionEnabled,
      isFalse,
    );
    expect(
      () =>
          BookingFlowConfig.fromMap(const {'deposit_option_enabled': 'maybe'}),
      throwsArgumentError,
    );
  });
}
