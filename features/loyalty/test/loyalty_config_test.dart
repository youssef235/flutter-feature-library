import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoyaltyConfig', () {
    test('defaults match module.yaml: redeem_enabled yes', () {
      expect(const LoyaltyConfig().redeemEnabled, isTrue);
    });

    test('fromMap parses every declared option', () {
      expect(LoyaltyConfig.fromMap(const {}).redeemEnabled, isTrue);
      expect(
          LoyaltyConfig.fromMap(const {'redeem_enabled': 'yes'})
              .redeemEnabled,
          isTrue);
      expect(
          LoyaltyConfig.fromMap(const {'redeem_enabled': 'no'})
              .redeemEnabled,
          isFalse);
    });

    test('fromMap rejects unknown values', () {
      expect(() => LoyaltyConfig.fromMap(const {'redeem_enabled': 'maybe'}),
          throwsArgumentError);
    });
  });
}
