/// Real HTTP transport check (loopback server replaying the backend's golden
/// responses): HttpApiClient + SpringBootStoreAdminRepository, owner bearer
/// token, /api/v1 prefix, 201/204/409 handling. Not a live backend run.
import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';

String _g(String n) =>
    File('../../docs/contracts/store-admin-$n.json').readAsStringSync();

void main() {
  test('full owner flow over real HTTP against golden responses', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final seen = <String>[];
    final auth = <String?>{};
    Map<String, dynamic>? statusBody;
    server.listen((req) async {
      final route =
          '${req.method} ${req.uri.path}${req.uri.hasQuery ? '?${req.uri.query}' : ''}';
      seen.add(route);
      auth.add(req.headers.value('authorization'));
      final body = await utf8.decoder.bind(req).join();
      var code = 200;
      String? out;
      const b = '/api/v1/store-admin/app1';
      if (route == 'GET $b/categories?page=0&size=20') {
        out = _g('categories-list');
      } else if (route == 'POST $b/categories') {
        code = 201;
        out = _g('category-create');
      } else if (route == 'GET $b/products?page=0&size=20') {
        out = _g('products-list');
      } else if (route == 'POST $b/products') {
        code = 201;
        out = _g('product-create');
      } else if (route == 'GET $b/orders?page=0&size=20') {
        out = _g('orders-list');
      } else if (req.method == 'PATCH' && req.uri.path.endsWith('/status')) {
        statusBody = jsonDecode(body) as Map<String, dynamic>;
        out = _g('order-status');
      } else if (route.startsWith('DELETE $b/products/')) {
        code = 204;
      } else if (route.startsWith('DELETE $b/categories/')) {
        code = 409;
        out = _g('category-not-empty-409');
      } else {
        code = 404;
        out = '{"message":"x","code":"NOT_FOUND"}';
      }
      req.response.statusCode = code;
      if (out != null) {
        req.response
          ..headers.contentType = ContentType.json
          ..write(out);
      }
      await req.response.close();
    });
    final api = HttpApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}/api/v1/',
    )..bearerToken = 'owner-token';
    final repo = SpringBootStoreAdminRepository(apiClient: api);

    expect((await repo.categories('app1')).single.name, 'Shoes');
    expect(
      (await repo.createCategory(
        'app1',
        const StoreAdminCategoryInput(name: 'Shoes'),
      )).id,
      startsWith('scat-'),
    );
    expect((await repo.products('app1')).single.name, 'Runner');
    await repo.createProduct(
      'app1',
      const StoreAdminProductInput(
        categoryId: 'c',
        name: 'Runner',
        price: 99.5,
      ),
    );
    final order = (await repo.orders('app1')).single;
    final changed = await repo.setOrderStatus(
      'app1',
      order.orderId,
      StoreOrderStatus.onTheWay,
    );
    expect(changed.status, StoreOrderStatus.onTheWay);
    expect(statusBody, {'status': 'ON_THE_WAY'});
    await repo.deleteProduct('app1', 'sp-1');
    await expectLater(
      repo.deleteCategory('app1', 'scat-1'),
      throwsA(
        isA<StoreAdminException>().having(
          (e) => e.code,
          'code',
          'CATEGORY_NOT_EMPTY',
        ),
      ),
    );
    expect(auth, {'Bearer owner-token'});
    expect(seen.length, 8);
  });
}
