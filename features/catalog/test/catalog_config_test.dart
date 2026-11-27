import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatalogConfig', () {
    test('defaults match module.yaml', () {
      const config = CatalogConfig();
      expect(config.showRatings, isTrue);
      expect(config.showCalories, isTrue);
    });

    test('fromMap parses declared values', () {
      final config = CatalogConfig.fromMap(const {
        'ratings': 'hidden',
        'calories': 'hidden',
      });
      expect(config.showRatings, isFalse);
      expect(config.showCalories, isFalse);
    });

    test('fromMap keeps defaults for absent keys', () {
      expect(CatalogConfig.fromMap(const {}), const CatalogConfig());
    });

    test('fromMap rejects undeclared values', () {
      expect(
        () => CatalogConfig.fromMap(const {'ratings': 'loud'}),
        throwsArgumentError,
      );
      expect(
        () => CatalogConfig.fromMap(const {'calories': 'yes'}),
        throwsArgumentError,
      );
    });
  });
}
