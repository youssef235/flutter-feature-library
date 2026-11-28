/// Parses the backend's real store-admin responses (golden files written by
/// StoreAdminContractFixturesTest, docs/contracts/store-admin-*.json; sha256 in
/// docs/contracts/store-admin-SHA256SUMS.txt).
import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _golden(String name) =>
    jsonDecode(
          File(
            '../../docs/contracts/store-admin-$name.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;

final class _Api implements ApiClient {
  _Api(this.reply, {this.error});
  final Map<String, dynamic> reply;
  final ApiException? error;
  final calls = <String>[];

  Map<String, dynamic> _go(String c) {
    calls.add(c);
    final e = error;
    if (e != null) throw e;
    return reply;
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async => _go('GET $path');
  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('POST $path');
  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('PUT $path');
  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('PATCH $path');
  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async => _go('DELETE $path');
}

ApiException _err(String name, int status) {
  final j = _golden(name);
  return ApiException(
    j['message'] as String,
    statusCode: status,
    code: j['code'] as String,
  );
}

void main() {
  test('categories list: one page, paging base 0, fields parsed', () async {
    final api = _Api(_golden('categories-list'));
    final cats = await SpringBootStoreAdminRepository(
      apiClient: api,
    ).categories('a');
    expect(api.calls, ['GET store-admin/a/categories?page=0&size=20']);
    expect(cats.single.id, 'scat-00000000-0000-0000-0000-000000000001');
    expect(cats.single.name, 'Shoes');
    expect(cats.single.productCount, 1);
    expect(cats.single.iconKey, isNull);
  });

  test('category create parses the 201 body', () async {
    final c = await SpringBootStoreAdminRepository(
      apiClient: _Api(_golden('category-create')),
    ).createCategory('a', const StoreAdminCategoryInput(name: 'Shoes'));
    expect(c.name, 'Shoes');
    expect(c.productCount, 0);
  });

  test(
    'products list and create parse nulls, sizes, colors and read-only fields',
    () async {
      final repo = SpringBootStoreAdminRepository(
        apiClient: _Api(_golden('products-list')),
      );
      final p = (await repo.products('a')).single;
      expect(p.name, 'Runner');
      expect(p.brand, '');
      expect(p.oldPrice, isNull);
      expect(p.price, 99.5);
      expect(p.sizes, ['M', 'L']);
      expect(p.colors, ['red']);
      expect([p.rating, p.ratingCount, p.soldCount], [0, 0, 0]);
      expect(p.imageUrl, 'https://cdn.example.com/runner.png');
      final created =
          await SpringBootStoreAdminRepository(
            apiClient: _Api(_golden('product-create')),
          ).createProduct(
            'a',
            const StoreAdminProductInput(
              categoryId: 'c',
              name: 'Runner',
              price: 99.5,
            ),
          );
      expect(created.id, 'sp-00000000-0000-0000-0000-000000000001');
      expect(created.imageUrl, 'https://cdn.example.com/runner.png');
    },
  );

  test('orders list and status change parse the order', () async {
    final list = await SpringBootStoreAdminRepository(
      apiClient: _Api(_golden('orders-list')),
    ).orders('a');
    final o = list.single;
    expect(o.orderId, 'au_00000000-0000-0000-0000-000000000000:SO-1001');
    expect(o.number, 'SO-1001');
    expect(o.status, StoreOrderStatus.preparing);
    expect(o.total, 99.5);
    expect(o.couponCode, isNull);
    final changed = await SpringBootStoreAdminRepository(
      apiClient: _Api(_golden('order-status')),
    ).setOrderStatus('a', o.orderId, StoreOrderStatus.onTheWay);
    expect(changed.status, StoreOrderStatus.onTheWay);
  });

  test('the real error bodies map to domain codes', () async {
    Future<StoreAdminException> run(
      String name,
      int status,
      Future<void> Function(SpringBootStoreAdminRepository) f,
    ) async {
      final repo = SpringBootStoreAdminRepository(
        apiClient: _Api(const {}, error: _err(name, status)),
      );
      try {
        await f(repo);
      } on StoreAdminException catch (e) {
        return e;
      }
      fail('no exception');
    }

    final notEmpty = await run(
      'category-not-empty-409',
      409,
      (r) => r.deleteCategory('a', 'c'),
    );
    expect(notEmpty.code, 'CATEGORY_NOT_EMPTY');
    final name = await run('invalid-name-400', 400, (r) async {
      await r.createCategory('a', const StoreAdminCategoryInput(name: ' '));
    });
    expect(name.code, 'INVALID_NAME');
    expect(name.message, 'Name is required (up to 120 characters).');
    final tr = await run('invalid-transition-409', 409, (r) async {
      await r.setOrderStatus('a', 'o', StoreOrderStatus.preparing);
    });
    expect(tr.code, 'INVALID_TRANSITION');
  });
}
