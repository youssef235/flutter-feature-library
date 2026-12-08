import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const codes = [
    'APP_NAME_REQUIRED',
    'APP_FEATURES_INVALID',
    'FEATURES_REQUIRED',
    'INVALID_ABI',
    'BUILD_ALREADY_RUNNING',
    'APP_NOT_FOUND',
    'BUILD_NOT_FOUND',
    'BUILD_NOT_READY',
  ];

  test('every backend app/build error code has its own Arabic message', () {
    final seen = <String>{};
    for (final c in codes) {
      // English backend text must never reach the user, whatever the status.
      final m = friendlyApiMessage(
        ApiException('raw english $c', statusCode: 400, code: c),
      );
      expect(RegExp(r'[\u0600-\u06FF]').hasMatch(m), isTrue, reason: c);
      expect(m, isNot(contains('raw english')), reason: c);
      expect(
        m,
        isNot('حصل خطأ. جرّب مرة تانية.'),
        reason: '$c has no generic fallback',
      );
      seen.add(m);
    }
    expect(seen.length, codes.length, reason: 'no two codes share a message');
  });

  test('an unmapped code is named on screen, still in Arabic', () {
    final m = friendlyApiMessage(
      const ApiException(
        'Could not register the package app.ab32 in Firebase.',
        statusCode: 400,
        code: 'APP_SOMETHING_NEW',
      ),
    );
    // The code alone read like a button that did nothing, so the customer is
    // told which code to quote; the server's English never reaches them.
    expect(m, contains('APP_SOMETHING_NEW'));
    expect(RegExp(r'[\u0600-\u06FF]').hasMatch(m), isTrue);
    expect(m, isNot(contains('Firebase')));
  });

  test('only a request that never reached the server says that', () {
    // A transport failure: the core says so in its own words, no status.
    expect(
      friendlyApiMessage(
        const ApiException('تعذّر الاتصال بالسيرفر. جرّب مرة تانية.'),
      ),
      contains('تعذّر الاتصال'),
    );
    // Our own parse failure, no status: not the network either.
    expect(
      friendlyApiMessage(const ApiException('رد غير متوقع من السيرفر')),
      isNot(contains('تعذّر الاتصال')),
    );
    // A 500 is the server answering, so it is never "could not connect".
    expect(
      friendlyApiMessage(const ApiException('boom', statusCode: 500)),
      isNot(contains('تعذّر الاتصال')),
    );
    // A 400 with a reason from the backend keeps that reason.
    expect(
      friendlyApiMessage(
        const ApiException('الصورة أكبر من 5 ميجا', statusCode: 400),
      ),
      'الصورة أكبر من 5 ميجا',
    );
    // An English 400 with a code shows the code, never the network.
    final english = friendlyApiMessage(
      const ApiException(
        'payload too large',
        statusCode: 400,
        code: 'MEDIA_TOO_LARGE',
      ),
    );
    expect(english, contains('MEDIA_TOO_LARGE'));
    expect(english, isNot(contains('تعذّر الاتصال')));
    expect(english, isNot(contains('payload too large')));
  });

  test('a failure in our own code is not blamed on the network', () {
    final m = friendlyApiMessage(StateError('null check'));
    expect(m, isNot(contains('تعذّر الاتصال')));
    expect(m, contains('غير متوقع'));
  });

  test('401 and 403 are told apart', () {
    expect(
      friendlyApiMessage(const ApiException('x', statusCode: 401)),
      isNot(friendlyApiMessage(const ApiException('x', statusCode: 403))),
    );
  });
}
