import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feature_store_payment/feature_store_payment.dart';

/// Answers every call with [reply], or throws [error]; records the path and
/// body so the test can check the exact wire shape.
final class _StubApi implements ApiClient {
  _StubApi({this.reply = const {}, this.error});

  final Map<String, dynamic> reply;
  final ApiException? error;
  String? lastPath;
  Object? lastBody;

  Map<String, dynamic> _answer() {
    final failure = error;
    if (failure != null) throw failure;
    return reply;
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    lastPath = path;
    return _answer();
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    lastPath = path;
    lastBody = body;
    return _answer();
  }

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async => throw UnimplementedError();
}

Map<String, dynamic> _reply({String status = 'PENDING'}) => {
  'id': 'pi-1',
  'amountMinor': 25000,
  'currency': 'EGP',
  'status': status,
  'checkoutUrl': 'http://localhost:8080/pay/pi-1',
};

void main() {
  group('PaymentIntentDto', () {
    test('reads the contract reply', () {
      final intent = PaymentIntentDto.fromJson(_reply()).intent;
      expect(intent.id, 'pi-1');
      expect(intent.amountMinor, 25000);
      expect(intent.currency, 'EGP');
      expect(intent.status, PaymentIntentStatus.pending);
      expect(intent.checkoutUrl, 'http://localhost:8080/pay/pi-1');
      expect(intent.isFinal, isFalse);
    });

    test('PAID, FAILED and CANCELED are final', () {
      for (final status in ['PAID', 'FAILED', 'CANCELED']) {
        final intent = PaymentIntentDto.fromJson(_reply(status: status)).intent;
        expect(intent.isFinal, isTrue, reason: status);
      }
    });

    test('an unknown status stays pending, never a made-up outcome', () {
      final intent = PaymentIntentDto.fromJson(_reply(status: 'PENDING_X'));
      expect(intent.intent.status, PaymentIntentStatus.pending);
      expect(intent.intent.isFinal, isFalse);
    });

    test('a lower-case currency is upper-cased', () {
      final json = _reply()..['currency'] = 'egp';
      expect(PaymentIntentDto.fromJson(json).intent.currency, 'EGP');
    });
  });

  group('SpringBootStorePaymentRepository intents', () {
    test('creates an intent on the user path for an order, with no amount',
        () async {
      final api = _StubApi(reply: _reply());
      final repo = SpringBootStorePaymentRepository(apiClient: api);

      final intent = await repo.createIntent(
        'u1',
        orderNumber: 'SO-1',
        amountMinor: 25000,
        description: 'طلب رقم 12',
      );

      expect(api.lastPath, 'payments/u1/intents');
      // The server takes the amount from the order: the body carries only
      // the order number and the description.
      expect(api.lastBody, {
        'orderNumber': 'SO-1',
        'description': 'طلب رقم 12',
      });
      expect(intent.checkoutUrl, 'http://localhost:8080/pay/pi-1');
    });

    test('reads one intent by id', () async {
      final api = _StubApi(reply: _reply(status: 'PAID'));
      final repo = SpringBootStorePaymentRepository(apiClient: api);

      final intent = await repo.intent('u1', 'pi-1');

      expect(api.lastPath, 'payments/u1/intents/pi-1');
      expect(intent.status, PaymentIntentStatus.paid);
      expect(intent.isFinal, isTrue);
    });

    test('INTENT_NOT_FOUND becomes an Arabic message', () async {
      final api = _StubApi(
        error: const ApiException('not found', statusCode: 404,
            code: 'INTENT_NOT_FOUND'),
      );
      final repo = SpringBootStorePaymentRepository(apiClient: api);

      await expectLater(
        repo.intent('u1', 'pi-9'),
        throwsA(
          isA<StorePaymentException>()
              .having((e) => e.code, 'code', 'intent_not_found')
              .having((e) => e.message, 'message', contains('النيّة غير موجودة')),
        ),
      );
    });

    test('a missing payments endpoint reads as unavailable, not not-found',
        () async {
      final api = _StubApi(
        error: const ApiException('Not Found', statusCode: 404),
      );
      final repo = SpringBootStorePaymentRepository(apiClient: api);

      await expectLater(
        repo.createIntent('u1', orderNumber: 'SO-1', amountMinor: 25000),
        throwsA(
          isA<StorePaymentException>()
              .having((e) => e.code, 'code', 'payment_unavailable')
              .having((e) => e.message, 'message', contains('غير متاحة')),
        ),
      );
    });

    test('AMOUNT_INVALID becomes an Arabic message', () async {
      final api = _StubApi(
        error: const ApiException('bad amount', statusCode: 400,
            code: 'AMOUNT_INVALID'),
      );
      final repo = SpringBootStorePaymentRepository(apiClient: api);

      await expectLater(
        repo.createIntent('u1', orderNumber: 'SO-1', amountMinor: 0),
        throwsA(
          isA<StorePaymentException>()
              .having((e) => e.code, 'code', 'amount_invalid')
              .having((e) => e.message, 'message', contains('أكبر من صفر')),
        ),
      );
    });
  });

  group('FakeStorePaymentRepository intents', () {
    test('refuses an amount outside the contract limits', () async {
      final repo = FakeStorePaymentRepository();
      await expectLater(
        repo.createIntent('u1', orderNumber: 'SO-1', amountMinor: 0),
        throwsA(isA<StorePaymentException>()),
      );
      await expectLater(
        repo.createIntent('u1', orderNumber: 'SO-1', amountMinor: 100000001),
        throwsA(isA<StorePaymentException>()),
      );
    });

    test('refuses an empty order number', () async {
      final repo = FakeStorePaymentRepository();
      await expectLater(
        repo.createIntent('u1', orderNumber: ' '),
        throwsA(isA<StorePaymentException>()),
      );
    });

    test('refuses a description over 200 characters', () async {
      final repo = FakeStorePaymentRepository();
      await expectLater(
        repo.createIntent(
          'u1',
          orderNumber: 'SO-1',
          amountMinor: 100,
          description: 'x' * 201,
        ),
        throwsA(isA<StorePaymentException>()),
      );
    });

    test('a settled intent reads back final', () async {
      final repo = FakeStorePaymentRepository();
      final created = await repo.createIntent('u1', orderNumber: 'SO-1', amountMinor: 25000);
      expect(created.isFinal, isFalse);

      repo.settle(created.id, PaymentIntentStatus.paid);

      final read = await repo.intent('u1', created.id);
      expect(read.status, PaymentIntentStatus.paid);
      expect(read.isFinal, isTrue);
    });

    test('an unknown intent is refused', () async {
      final repo = FakeStorePaymentRepository();
      await expectLater(
        repo.intent('u1', 'pi-nope'),
        throwsA(isA<StorePaymentException>()),
      );
    });
  });
}
