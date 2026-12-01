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

  test('401 and 403 are told apart', () {
    expect(
      friendlyApiMessage(const ApiException('x', statusCode: 401)),
      isNot(friendlyApiMessage(const ApiException('x', statusCode: 403))),
    );
  });
}
