import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loadFor makes the signed-in user the feature user id', () {
    final feature = MyBookingsFeature()
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    expect(feature.userId, 'guest-user');
    feature.loadFor('u-42');
    expect(feature.userId, 'u-42');
  });
}
