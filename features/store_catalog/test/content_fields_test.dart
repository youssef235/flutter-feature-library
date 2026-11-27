import 'package:flutter_test/flutter_test.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';

void main() {
  Map<String, dynamic> json({Object? iconKey, Object? imageUrl}) => {
        'id': 'p1',
        'categoryId': 'c1',
        'name': 'منتج',
        'price': 10,
        'rating': 4.5,
        if (iconKey != null) 'iconKey': iconKey,
        if (imageUrl != null) 'imageUrl': imageUrl,
      };

  test('product DTO reads iconKey and imageUrl from the backend', () {
    final p = StoreProductDto.fromJson(
      json(iconKey: 'shoes', imageUrl: 'https://x/y.png'),
    ).product;
    expect(p.iconKey, 'shoes');
    expect(p.imageUrl, 'https://x/y.png');
  });

  test('missing fields stay null (neutral placeholder, no name guessing)', () {
    final p = StoreProductDto.fromJson(json()).product;
    expect(p.iconKey, isNull);
    expect(p.imageUrl, isNull);
  });
}
