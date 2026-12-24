import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api implements ApiClient {
  _Api(this.reply);

  final Map<String, dynamic> reply;
  final List<String> paths = [];

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    paths.add(path);
    return reply;
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => const {};

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => const {};

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => const {};

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async => const {};
}

Map<String, dynamic> _product(String id, double price, int sold) => {
  'id': id,
  'categoryId': 'c1',
  'name': 'منتج $id',
  'brand': 'براند',
  'description': '',
  'price': price,
  'oldPrice': null,
  'discountPercent': null,
  'rating': 4.5,
  'ratingCount': 10,
  'soldCount': sold,
  'isNew': false,
  'sizes': const <String>[],
  'colors': const <String>[],
  'imageUrl': 'https://example.test/i.png',
};

void main() {
  test(
    'the search request carries the text only, as the contract says',
    () async {
      final api = _Api({
        'products': [_product('a', 100, 5)],
      });
      final repo = SpringBootStoreCatalogRepository(apiClient: api);

      await repo.search('سنيكرز', StoreSort.priceDesc);

      expect(api.paths, hasLength(1));
      expect(api.paths.single, startsWith('store/search?q='));
      expect(api.paths.single.contains('sort='), isFalse);
    },
  );

  test('the chips still order the rows the server sent', () async {
    final api = _Api({
      'products': [
        _product('cheap', 100, 50),
        _product('dear', 900, 2),
        _product('middle', 400, 20),
      ],
    });
    final repo = SpringBootStoreCatalogRepository(apiClient: api);

    final byPrice = await repo.search('x', StoreSort.priceDesc);
    expect([for (final p in byPrice) p.id], ['dear', 'middle', 'cheap']);

    final bySold = await repo.search('x', StoreSort.bestSelling);
    expect([for (final p in bySold) p.id], ['cheap', 'middle', 'dear']);
  });
}
