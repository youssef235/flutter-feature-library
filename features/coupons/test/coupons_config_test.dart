import 'package:feature_coupons/feature_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CouponsConfig', () {
    test('defaults match module.yaml: progress_visible yes', () {
      const config = CouponsConfig();
      expect(config.progressVisible, isTrue);
    });

    test('fromMap parses every declared option', () {
      expect(CouponsConfig.fromMap(const {}).progressVisible, isTrue);
      expect(
        CouponsConfig.fromMap(const {
          'progress_visible': 'yes',
        }).progressVisible,
        isTrue,
      );
      expect(
        CouponsConfig.fromMap(const {'progress_visible': 'no'}).progressVisible,
        isFalse,
      );
    });

    test('fromMap rejects unknown values', () {
      expect(
        () => CouponsConfig.fromMap(const {'progress_visible': 'maybe'}),
        throwsArgumentError,
      );
    });
  });
}
