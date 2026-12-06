import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

/// The cubit catches StoreOrdersException only, so anything else the
/// repository let through used to escape and leave the orders screen on an
/// endless spinner (a transport error, or a token the route rejects).
class _Api implements ApiClient {
  _Api(this.failure);

  final Object failure;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async => throw failure;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('an ApiException keeps its status code and message', () {
    const failure = ApiException(
      'This token type cannot use this route.',
      statusCode: 403,
      code: 'WRONG_TOKEN_TYPE',
    );
    final repo = SpringBootStoreOrdersRepository(apiClient: _Api(failure));
    expect(
      () => repo.orders('u', 'all'),
      throwsA(
        isA<StoreOrdersException>()
            .having((e) => e.code, 'code', 'server')
            .having((e) => e.message, 'message', failure.message),
      ),
    );
  });

  test('a transport error becomes a readable StoreOrdersException', () {
    final repo = SpringBootStoreOrdersRepository(
      apiClient: _Api(StateError('connection closed')),
    );
    expect(
      () => repo.orders('u', 'all'),
      throwsA(
        isA<StoreOrdersException>().having((e) => e.code, 'code', 'unreachable'),
      ),
    );
  });

  test('a hanging call ends on the timeout instead of a spinner', () {
    final repo = SpringBootStoreOrdersRepository(
      apiClient: _Api(TimeoutException('slow')),
    );
    expect(
      () => repo.order('u', 'SH-1'),
      throwsA(
        isA<StoreOrdersException>().having((e) => e.code, 'code', 'unreachable'),
      ),
    );
  });
}
