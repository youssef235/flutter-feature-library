import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the last call; replies with one minimal valid cart view.
class _FakeApi implements ApiClient {
  String? lastMethod;
  String? lastPath;
  Object? lastBody;

  Future<Map<String, dynamic>> _record(String m, String p, Object? b) async {
    lastMethod = m;
    lastPath = p;
    lastBody = b;
    return const {
      'entries': <dynamic>[],
      'itemCount': 0,
      'subtotal': 0.0,
      'seasonDiscount': 0.0,
      'shippingMethod': 'ARAMEX',
      'shippingLabel': 'أرامكس',
      'shippingCost': 45.0,
      'total': 45.0,
      'freeShippingThreshold': 5000.0,
      'remainingForFreeShipping': 5000.0,
    };
  }

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => _record('PATCH', path, body);

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) => _record('DELETE', path, null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SpringBootStoreCartRepository wire methods', () {
    late _FakeApi api;
    late SpringBootStoreCartRepository repo;

    setUp(() {
      api = _FakeApi();
      repo = SpringBootStoreCartRepository(apiClient: api);
    });

    test('changeQuantity sends PATCH with the quantity body', () async {
      await repo.changeQuantity('u1', 'entry-9', 3, ShippingMethod.delivery);
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, 'store-cart/u1/items/entry-9?shipping=DELIVERY');
      expect(api.lastBody, {'quantity': 3});
    });

    test('remove sends DELETE on the item path', () async {
      await repo.remove('u1', 'entry-9', ShippingMethod.delivery);
      expect(api.lastMethod, 'DELETE');
      expect(api.lastPath, 'store-cart/u1/items/entry-9?shipping=DELIVERY');
    });
  });
}
