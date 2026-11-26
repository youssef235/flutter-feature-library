import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a product payload composes into a favorite card', () {
    final dto = StoreFavoriteDto.fromProductJson('sp-air-runner', const {
      'name': 'سنيكرز إير رانر',
      'brand': 'نايك سبورت',
      'price': 1499,
    });
    expect(dto.product.productId, 'sp-air-runner');
    expect(dto.product.name, 'سنيكرز إير رانر');
    expect(dto.product.brand, 'نايك سبورت');
    expect(dto.product.price, 1499);
  });
}
