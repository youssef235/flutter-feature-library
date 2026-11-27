import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('onUserSignedIn replaces the guest user id', () {
    final feature = BookingRatingFeature();
    expect(feature.userId, 'guest-user');
    feature.onUserSignedIn('user-42');
    expect(feature.userId, 'user-42');
  });
}
