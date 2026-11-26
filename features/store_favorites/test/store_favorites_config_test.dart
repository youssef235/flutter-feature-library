import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = StoreFavoritesConfig();
    expect(config.gridColumns, 2);
    expect(StoreFavoritesConfig.defaults.gridColumns, 2);
  });

  test('copyWith overrides only the given option', () {
    const config = StoreFavoritesConfig();
    expect(config.copyWith(gridColumns: 3).gridColumns, 3);
    expect(config.copyWith().gridColumns, 2);
  });
}
