import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cat = StoreAdminCategory(id: 'scat-a', name: 'أحذية');
const _prod = StoreAdminProduct(
  id: 'sp-a',
  categoryId: 'scat-a',
  name: 'حذاء',
  price: 100,
  soldCount: 3,
);
const _order = StoreAdminOrder(
  orderId: 'u1:1',
  number: '1',
  status: StoreOrderStatus.preparing,
  total: 100,
  itemCount: 2,
);

FakeStoreAdminRepository _repo() => FakeStoreAdminRepository(
  categories: [_cat],
  products: [_prod],
  orders: [_order],
);

Future<void> _mount(WidgetTester t, StoreAdminRepository r) async {
  await t.pumpWidget(
    MaterialApp(
      home: StoreAdminScreen.create(repository: r, appId: 'app1'),
    ),
  );
  await t.pumpAndSettle();
}

final class _Api implements ApiClient {
  final calls = <String>[];
  Object? body;
  ApiException? error;
  Map<String, dynamic> Function(String path)? onGet;

  Map<String, dynamic> _go(String c, Object? b) {
    calls.add(c);
    body = b;
    final e = error;
    if (e != null) throw e;
    return {
      'id': 'x',
      'orderId': 'u1:1',
      'number': 1,
      'status': 'ON_THE_WAY',
      ...?(b as Map<String, dynamic>?),
    };
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    calls.add('GET $path');
    final e = error;
    if (e != null) throw e;
    return onGet!(path);
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('POST $path', body);
  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('PUT $path', body);
  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('PATCH $path', body);
  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async => _go('DELETE $path', null);
}

void main() {
  group('screen on the in-memory API', () {
    testWidgets('lists categories, products, orders', (t) async {
      await _mount(t, _repo());
      expect(find.text('أحذية'), findsOneWidget);
      await t.tap(find.text('المنتجات'));
      await t.pumpAndSettle();
      expect(find.text('حذاء'), findsOneWidget);
      await t.tap(find.text('الطلبات'));
      await t.pumpAndSettle();
      expect(find.textContaining('قيد التجهيز'), findsOneWidget);
    });

    testWidgets('empty states are honest', (t) async {
      await _mount(t, FakeStoreAdminRepository());
      expect(find.text('لا توجد أقسام بعد. أضف أول قسم.'), findsOneWidget);
      await t.tap(find.text('المنتجات'));
      await t.pumpAndSettle();
      expect(find.text('لا توجد منتجات بعد.'), findsOneWidget);
      await t.tap(find.text('الطلبات'));
      await t.pumpAndSettle();
      expect(find.text('لا توجد طلبات بعد.'), findsOneWidget);
    });

    testWidgets('add, edit and delete a category', (t) async {
      final r = _repo();
      await _mount(t, r);
      await t.tap(find.byKey(const Key('add-category')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('cat-name')), 'شنط');
      await t.tap(find.byKey(const Key('save-category')));
      await t.pumpAndSettle();
      expect(find.text('شنط'), findsOneWidget);

      await t.tap(find.text('شنط'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('cat-name')), 'شنط جلد');
      await t.tap(find.byKey(const Key('save-category')));
      await t.pumpAndSettle();
      expect(find.text('شنط جلد'), findsOneWidget);
      expect(find.text('شنط'), findsNothing);

      final id = (await r.categories('app1')).last.id;
      await t.tap(find.byKey(Key('delete-category-$id')));
      await t.pumpAndSettle();
      await t.tap(find.text('حذف'));
      await t.pumpAndSettle();
      expect(find.text('شنط جلد'), findsNothing);
    });

    testWidgets('deleting a category with products shows the error', (t) async {
      await _mount(t, _repo());
      await t.tap(find.byKey(const Key('delete-category-scat-a')));
      await t.pumpAndSettle();
      await t.tap(find.text('حذف'));
      await t.pumpAndSettle();
      expect(find.textContaining('القسم فيه منتجات'), findsWidgets);
      expect(find.text('أحذية'), findsOneWidget);
    });

    testWidgets('add, edit, delete a product; bad price is refused', (t) async {
      final r = _repo();
      await _mount(t, r);
      await t.tap(find.text('المنتجات'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('add-product')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('prod-name')), 'شبشب');
      await t.tap(find.byKey(const Key('save-product')));
      await t.pumpAndSettle();
      expect(find.text('السعر لازم يكون أكبر من صفر.'), findsOneWidget);
      expect((await r.products('app1')).length, 1);

      await t.enterText(find.byKey(const Key('prod-price')), '50');
      await t.tap(find.byKey(const Key('save-product')));
      await t.pumpAndSettle();
      expect(find.text('شبشب'), findsOneWidget);

      await t.tap(find.text('شبشب'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('prod-price')), '75');
      await t.tap(find.byKey(const Key('save-product')));
      await t.pumpAndSettle();
      expect((await r.products('app1')).last.price, 75);

      final id = (await r.products('app1')).last.id;
      await t.tap(find.byKey(Key('delete-product-$id')));
      await t.pumpAndSettle();
      await t.tap(find.text('حذف'));
      await t.pumpAndSettle();
      expect(find.text('شبشب'), findsNothing);
    });

    testWidgets(
      'the product form sends جديد and the old price, and refuses an old '
      'price below the price',
      (t) async {
        // A tall viewport keeps the whole product form on screen, so the
        // switch at the bottom of the dialog is tappable.
        t.view.physicalSize = const Size(900, 1800);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final r = _repo();
        await _mount(t, r);
        await t.tap(find.text('المنتجات'));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('add-product')));
        await t.pumpAndSettle();
        await t.enterText(find.byKey(const Key('prod-name')), 'كوتشي');
        await t.enterText(find.byKey(const Key('prod-price')), '100');
        await t.enterText(find.byKey(const Key('prod-old-price')), '90');
        await t.tap(find.byKey(const Key('save-product')));
        await t.pumpAndSettle();
        expect(
          find.text('السعر قبل الخصم لازم يكون أكبر من السعر.'),
          findsOneWidget,
        );
        expect((await r.products('app1')).length, 1);

        await t.enterText(find.byKey(const Key('prod-old-price')), '120');
        await t.ensureVisible(find.byKey(const Key('prod-new')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('prod-new')));
        await t.pumpAndSettle();
        expect(
          t.widget<SwitchListTile>(find.byKey(const Key('prod-new'))).value,
          isTrue,
        );
        await t.tap(find.byKey(const Key('save-product')));
        await t.pumpAndSettle();
        final saved = (await r.products('app1')).last;
        expect(saved.name, 'كوتشي');
        expect(saved.price, 100);
        expect(saved.oldPrice, 120);
        expect(saved.isNew, isTrue);
      },
    );

    testWidgets(
      'order status: valid change works, only valid options offered',
      (t) async {
        final r = _repo();
        await _mount(t, r);
        await t.tap(find.text('الطلبات'));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('status-u1:1')));
        await t.pumpAndSettle();
        expect(find.text('تم التسليم'), findsNothing);
        expect(find.text('في الطريق'), findsOneWidget);
        await t.tap(find.text('في الطريق'));
        await t.pumpAndSettle();
        expect(
          (await r.orders('app1')).single.status,
          StoreOrderStatus.onTheWay,
        );
      },
    );

    testWidgets('load failure shows message and retry', (t) async {
      final r = _repo()
        ..failNext = const StoreAdminException('SERVER', 'السيرفر مش متاح.');
      await _mount(t, r);
      expect(find.text('السيرفر مش متاح.'), findsWidgets);
      await t.tap(find.text('إعادة المحاولة'));
      await t.pumpAndSettle();
      expect(find.text('أحذية'), findsOneWidget);
    });
  });

  group('fake repository rules', () {
    test('invalid transition is refused', () async {
      final r = _repo();
      expect(
        () => r.setOrderStatus('app1', 'u1:1', StoreOrderStatus.delivered),
        throwsA(
          isA<StoreAdminException>().having(
            (e) => e.code,
            'code',
            'INVALID_TRANSITION',
          ),
        ),
      );
    });

    test('non http image url is refused', () async {
      final r = _repo();
      expect(
        () => r.createCategory(
          'app1',
          const StoreAdminCategoryInput(name: 'x', imageUrl: 'javascript:1'),
        ),
        throwsA(isA<StoreAdminException>()),
      );
    });

    test('product and category imageUrl: only http/https, Arabic message', () {
      const msg = 'رابط الصورة لازم يبدأ بـ http أو https.';
      StoreAdminProductInput p(String? u) => StoreAdminProductInput(
        categoryId: 'c1',
        name: 'x',
        price: 1,
        imageUrl: u,
      );
      for (final bad in [
        'javascript:alert(1)',
        'ftp://h/a.png',
        'file:///etc/passwd',
        'data:image/png;base64,AAAA',
        '//h/a.png',
        'not a url',
        'https://',
      ]) {
        expect(validateProduct(p(bad)), msg, reason: bad);
        expect(
          validateCategory(StoreAdminCategoryInput(name: 'x', imageUrl: bad)),
          msg,
          reason: bad,
        );
      }
      for (final ok in [
        null,
        '',
        '  ',
        'http://h/a.png',
        ' https://h/a.png ',
      ]) {
        expect(validateProduct(p(ok)), isNull, reason: '$ok');
      }
    });
  });

  group('SpringBootStoreAdminRepository', () {
    test('paging starts at the base constant and follows total', () async {
      expect(storeAdminPageBase, 0);
      final api = _Api()
        ..onGet = (p) {
          final page = int.parse(
            RegExp(r'page=(\d+)').firstMatch(p)!.group(1)!,
          );
          return {
            'items': [
              {'id': 'scat-$page', 'name': 'c$page'},
            ],
            'page': page,
            'size': 1,
            'total': 2,
          };
        };
      final repo = SpringBootStoreAdminRepository(apiClient: api, pageSize: 1);
      final cats = await repo.categories('a b');
      expect(cats.map((c) => c.id), ['scat-0', 'scat-1']);
      expect(api.calls, [
        'GET store-admin/a%20b/categories?page=0&size=1',
        'GET store-admin/a%20b/categories?page=1&size=1',
      ]);
    });

    test(
      'product body has no stock/rating/sold, order status is PATCHed',
      () async {
        final api = _Api();
        final repo = SpringBootStoreAdminRepository(apiClient: api);
        await repo.createProduct(
          'a',
          const StoreAdminProductInput(
            categoryId: 'c',
            name: ' n ',
            price: 5,
            oldPrice: 9,
            isNew: true,
            sizes: ['M'],
          ),
        );
        final body = api.body! as Map<String, Object?>;
        expect(api.calls.single, 'POST store-admin/a/products');
        expect(body.keys.toSet(), {
          'categoryId',
          'name',
          'brand',
          'description',
          'price',
          'oldPrice',
          'isNew',
          'sizes',
          'colors',
        });
        expect(body['name'], 'n');
        // The two fields the dashboard used to hide go out on the wire.
        expect(body['oldPrice'], 9);
        expect(body['isNew'], isTrue);
        await repo.setOrderStatus('a', 'u1:1', StoreOrderStatus.onTheWay);
        expect(api.calls.last, 'PATCH store-admin/a/orders/u1%3A1/status');
        expect(api.body, {'status': 'ON_THE_WAY'});
      },
    );

    test('maps backend errors to Arabic domain errors', () async {
      final api = _Api();
      final repo = SpringBootStoreAdminRepository(apiClient: api);
      api.error = const ApiException(
        'x',
        statusCode: 409,
        code: 'CATEGORY_NOT_EMPTY',
      );
      await expectLater(
        repo.deleteCategory('a', 'c'),
        throwsA(
          isA<StoreAdminException>().having(
            (e) => e.code,
            'code',
            'CATEGORY_NOT_EMPTY',
          ),
        ),
      );
      api.error = const ApiException(
        'x',
        statusCode: 403,
        code: 'NOT_APP_OWNER',
      );
      await expectLater(
        repo.categories('a'),
        throwsA(
          isA<StoreAdminException>().having(
            (e) => e.code,
            'code',
            'NOT_APP_OWNER',
          ),
        ),
      );
      api.error = const ApiException(
        'x',
        statusCode: 409,
        code: 'INVALID_TRANSITION',
      );
      await expectLater(
        repo.setOrderStatus('a', 'o', StoreOrderStatus.delivered),
        throwsA(
          isA<StoreAdminException>().having(
            (e) => e.code,
            'code',
            'INVALID_TRANSITION',
          ),
        ),
      );
    });
  });
}
