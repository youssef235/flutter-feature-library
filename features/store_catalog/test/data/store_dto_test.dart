import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _product() => {
  'id': 'sp-air-runner',
  'categoryId': 'scat-shoes',
  'name': 'سنيكرز إير رانر',
  'brand': 'نايك سبورت',
  'description': 'وصف',
  'price': 1499.0,
  'oldPrice': 2200.0,
  'discountPercent': 32,
  'rating': 4.7,
  'ratingCount': 1240,
  'soldCount': 320,
  'isNew': false,
  'sizes': ['٤٠', '٤١'],
  'colors': ['بنفسجي ليلي'],
};

void main() {
  test('product DTO parses the backend wire shape', () {
    final p = StoreProductDto.fromJson(_product()).product;
    expect(p.id, 'sp-air-runner');
    expect(p.price, 1499);
    expect(p.oldPrice, 2200);
    expect(p.discountPercent, 32);
    expect(p.sizes, ['٤٠', '٤١']);
    expect(p.isNew, isFalse);
  });

  test('a product with no rating yet parses as zero, not a crash', () {
    // The backend is moving rating/ratingCount to be computed from
    // store_reviews; a product nobody reviewed has no number to send, and the
    // whole product page must still draw «٠ (٠ تقييم)».
    final json = _product()
      ..remove('rating')
      ..remove('ratingCount');
    final p = StoreProductDto.fromJson(json).product;
    expect(p.rating, 0);
    expect(p.ratingCount, 0);
  });

  test('home DTO parses the full bundle', () {
    final home = StoreHomeDto.fromJson({
      'storeName': 'ستايل هب',
      'categories': [
        {
          'id': 'scat-shoes',
          'name': 'أحذية',
          'subtitle': 'سنيكرز',
          'productCount': 124,
        },
      ],
      'flashProducts': [_product()],
      'flashEndsAt': '2026-11-27T00:00:00Z',
      'newProducts': [],
    }).home;
    expect(home.storeName, 'ستايل هب');
    expect(home.categories.single.productCount, 124);
    expect(home.flashProducts.single.id, 'sp-air-runner');
    expect(home.newProducts, isEmpty);
  });

  test('a home the backend sends without a flash end still parses', () {
    final home = StoreHomeDto.fromJson(const {
      'storeName': 'ستايل هب',
      'categories': <dynamic>[],
      'flashProducts': <dynamic>[],
      'newProducts': <dynamic>[],
    }).home;
    // Ended, not a countdown the store invented.
    expect(home.flashEndsAt.millisecondsSinceEpoch, 0);
    expect(home.storeName, 'ستايل هب');
  });

  test('missing optional fields default safely', () {
    final p = StoreProductDto.fromJson({
      'id': 'x',
      'categoryId': 'c',
      'name': 'ن',
      'price': 100,
      'rating': 4.0,
    }).product;
    expect(p.oldPrice, isNull);
    expect(p.discountPercent, isNull);
    expect(p.sizes, isEmpty);
  });

  Map<String, dynamic> homeJson({Object? banner}) => {
    'storeName': 'ستايل هب',
    'categories': <dynamic>[],
    'flashProducts': <dynamic>[],
    'flashEndsAt': '2026-11-29T10:00:00Z',
    'newProducts': <dynamic>[],
    if (banner != null) 'banner': banner,
  };

  test('home banner parses from the dashboard fields', () {
    final home = StoreHomeDto.fromJson(
      homeJson(
        banner: {
          'imageUrl': 'https://x/b.jpg',
          'title': 'عرض',
          'subtitle': 'خصم',
          'ctaLabel': 'تسوّق',
        },
      ),
    ).home;
    expect(home.banner?.imageUrl, 'https://x/b.jpg');
    expect(home.banner?.title, 'عرض');
    expect(home.banner?.ctaLabel, 'تسوّق');
  });

  test(
    'home DTO reads the featured picks, and none when the key is absent',
    () {
      final withPicks = StoreHomeDto.fromJson({
        ...homeJson(),
        'featuredProducts': [_product()],
      }).home;
      expect(withPicks.featuredProducts.single.id, 'sp-air-runner');
      expect(StoreHomeDto.fromJson(homeJson()).home.featuredProducts, isEmpty);
    },
  );

  test('home without a banner (or with an empty imageUrl) has none', () {
    expect(StoreHomeDto.fromJson(homeJson()).home.banner, isNull);
    expect(
      StoreHomeDto.fromJson(homeJson(banner: {'imageUrl': ''})).home.banner,
      isNull,
    );
  });
}
