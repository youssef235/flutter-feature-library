import 'package:app_core/app_core.dart';
import 'package:banna_app/app_admin_family.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which admin family the dashboard talks to. The server gates a family by the
/// app's features, so the dashboard reads them from the same place: an app on
/// the empty template with store and booking features answers on both, and a
/// store-only app is refused on the booking family.
void main() {
  test('a mixed app answers on both families, store first', () {
    expect(
      adminFamiliesFor(
        const ['auth', 'store_catalog', 'store_cart', 'booking_catalog'],
        templateId: 'blank',
      ),
      ['store-admin', 'booking-admin'],
    );
  });

  test('a single-family app answers on its own family', () {
    expect(
      adminFamiliesFor(const ['auth', 'store_catalog'], templateId: 'store'),
      ['store-admin'],
    );
    expect(
      adminFamiliesFor(
        const ['auth', 'booking_catalog', 'booking_flow'],
        templateId: 'bookings',
      ),
      ['booking-admin'],
    );
    // The restaurant catalog's ids carry no family prefix of their own.
    expect(
      adminFamiliesFor(const ['auth', 'catalog', 'cart'], templateId: 'restaurant'),
      ['restaurant-admin'],
    );
  });

  test('an app whose features name no family falls back to its template', () {
    expect(adminFamiliesFor(const [], templateId: 'bookings'), ['booking-admin']);
    expect(adminFamiliesFor(const ['auth'], templateId: 'restaurant'),
        ['restaurant-admin']);
  });

  test('a refused family is skipped and the next one is used', () async {
    final tried = <String>[];
    final answer = await onAdminFamily(
      const ['store-admin', 'booking-admin'],
      (family) async {
        tried.add(family);
        if (family == 'store-admin') {
          throw const ApiException('not this app', statusCode: 403,
              code: 'NOT_APP_FAMILY');
        }
        return 'ok';
      },
    );
    expect(answer, 'ok');
    expect(tried, ['store-admin', 'booking-admin']);
  });

  test('a family gated off by the features (FEATURE_NOT_ENABLED) is skipped '
      'too, so the next family answers', () async {
    final tried = <String>[];
    final answer = await onAdminFamily(
      const ['store-admin', 'booking-admin'],
      (family) async {
        tried.add(family);
        if (family == 'store-admin') {
          throw const ApiException('feature off', statusCode: 403,
              code: 'FEATURE_NOT_ENABLED');
        }
        return 'ok';
      },
    );
    expect(answer, 'ok');
    expect(tried, ['store-admin', 'booking-admin']);
  });

  test('when every family is gated off, the feature message is what surfaces',
      () async {
    await expectLater(
      onAdminFamily(const ['store-admin', 'booking-admin'], (family) async {
        throw const ApiException('feature off', statusCode: 403,
            code: 'FEATURE_NOT_ENABLED');
      }),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'FEATURE_NOT_ENABLED'),
      ),
    );
  });

  test('any other failure is thrown as it came, never retried elsewhere',
      () async {
    final tried = <String>[];
    await expectLater(
      onAdminFamily(const ['store-admin', 'booking-admin'], (family) async {
        tried.add(family);
        throw const ApiException('boom', statusCode: 500, code: 'SERVER');
      }),
      throwsA(isA<ApiException>()),
    );
    expect(tried, ['store-admin']);
  });
}
