import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api implements ApiClient {
  _Api(this.failure);
  final ApiException failure;
  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => throw failure;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  Future<MyBookingsException> cancelWith(ApiException f) async {
    try {
      await SpringBootMyBookingsRepository(apiClient: _Api(f)).cancel('u', 'b');
    } on MyBookingsException catch (e) {
      return e;
    }
    fail('no exception');
  }

  test('NOT_CANCELABLE and BOOKING_NOT_FOUND get Arabic messages', () async {
    final a = await cancelWith(
      const ApiException('x', statusCode: 409, code: 'NOT_CANCELABLE'),
    );
    expect(a.code, 'not_cancelable');
    expect(a.message, contains('لا يمكن إلغاء'));
    final b = await cancelWith(
      const ApiException('x', statusCode: 404, code: 'BOOKING_NOT_FOUND'),
    );
    expect(b.code, 'not_found');
    expect(
      (await cancelWith(const ApiException('x', statusCode: 401))).code,
      'unauthorized',
    );
  });
}
