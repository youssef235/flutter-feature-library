import 'package:feature_rating/feature_rating.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RatingConfig', () {
    test('defaults match module.yaml', () {
      const config = RatingConfig();
      expect(config.courierTipEnabled, isTrue);
      expect(RatingConfig.fromMap(const {}), config);
    });

    test('parses the declared options and rejects unknowns', () {
      expect(
        RatingConfig.fromMap(const {
          'courier_tip': 'disabled',
        }).courierTipEnabled,
        isFalse,
      );
      expect(
        () => RatingConfig.fromMap(const {'courier_tip': 'golden'}),
        throwsArgumentError,
      );
    });
  });
}
