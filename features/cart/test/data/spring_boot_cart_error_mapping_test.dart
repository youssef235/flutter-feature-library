import 'package:app_core/app_core.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// The load and mutation paths must turn a transport failure (ApiException)
/// into a CartException: the cubit catches only CartException, so a raw
/// ApiException used to escape the unawaited loadFor and leave the cart
/// screen on an endless spinner (seen live with the backend down).
class _Api implements ApiClient {
  _Api(this.failure);

  final ApiException failure;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async => throw failure;

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => throw failure;

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async => throw failure;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  const failure = ApiException('تعذّر الاتصال بالسيرفر. جرّب مرة تانية.');
  final repo = SpringBootCartRepository(apiClient: _Api(failure));

  test('cartOf maps ApiException to CartException with the message', () {
    expect(
      () => repo.cartOf('u'),
      throwsA(
        isA<CartException>()
            .having((e) => e.code, 'code', 'server')
            .having((e) => e.message, 'message', failure.message),
      ),
    );
  });

  test('save maps ApiException to CartException', () {
    expect(
      () => repo.save('u', const [], null),
      throwsA(isA<CartException>().having((e) => e.code, 'code', 'server')),
    );
  });

  test('clear maps ApiException to CartException', () {
    expect(
      () => repo.clear('u'),
      throwsA(isA<CartException>().having((e) => e.code, 'code', 'server')),
    );
  });
}
