import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('onUserSignedIn replaces the guest user id', () {
    final feature = BookingFlowFeature();
    expect(feature.userId, 'guest-user');
    feature.onUserSignedIn('user-42');
    expect(feature.userId, 'user-42');
  });
}
