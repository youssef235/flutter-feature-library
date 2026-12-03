import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

/// myOrders must turn a transport failure (ApiException) into an
/// OrdersException: the cubit catches only OrdersException, so a raw
/// ApiException used to escape the unawaited loadFor and leave the orders
/// screen on an endless spinner.
class _Api implements ApiClient {
  _Api(this.failure);

  final ApiException failure;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async => throw failure;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  const failure = ApiException('تعذّر الاتصال بالسيرفر. جرّب مرة تانية.');
  final repo = SpringBootOrdersRepository(apiClient: _Api(failure));

  test('myOrders maps ApiException to OrdersException with the message', () {
    expect(
      () => repo.myOrders('u'),
      throwsA(
        isA<OrdersException>()
            .having((e) => e.code, 'code', 'server')
            .having((e) => e.message, 'message', failure.message),
      ),
    );
  });
}
