import 'package:feature_favorites/feature_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FavoritesConfig', () {
    test('defaults match module.yaml', () {
      const config = FavoritesConfig();
      expect(config.ratingsVisible, isTrue);
      expect(FavoritesConfig.fromMap(const {}), config);
    });

    test('parses the declared options', () {
      expect(
        FavoritesConfig.fromMap(const {'ratings': 'hidden'}).ratingsVisible,
        isFalse,
      );
      expect(
        FavoritesConfig.fromMap(const {'ratings': 'visible'}).ratingsVisible,
        isTrue,
      );
    });

    test('rejects an undeclared option value', () {
      expect(
        () => FavoritesConfig.fromMap(const {'ratings': 'glowing'}),
        throwsArgumentError,
      );
    });
  });
}
