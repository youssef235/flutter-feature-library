/// Which admin family an app's data lives on, by template id.
///
/// The server keeps a family's routes apart: a store app's data answers on
/// `store-admin`, a restaurant's on `restaurant-admin`, a bookings app's on
/// `booking-admin`. Since 21 Dec the server gates those routes by the app's
/// features alone and refuses with `403 FEATURE_NOT_ENABLED`; the older
/// `403 NOT_APP_FAMILY` answer is gone from it (an older build still sends it,
/// so both are handled the same way here).
library;

import 'package:app_core/app_core.dart';

String adminFamilyFor(String templateId) => switch (templateId) {
  'restaurant' => 'restaurant-admin',
  'bookings' => 'booking-admin',
  _ => 'store-admin',
};

/// The admin families an app answers on, by the features it composed.
///
/// The server gates a family by the app's features, not by its template: a
/// mixed app (store + booking on the empty template) answers on both
/// `store-admin` and `booking-admin`, while a store-only app is refused on
/// `booking-admin` with `403 NOT_APP_FAMILY`. So the dashboard asks this list
/// instead of guessing one family from the template id.
///
/// The families' data is the app's, not the family's: the same password-reset
/// request reads back identically from every family the app answers on. The
/// order therefore only decides which family a write is sent to, and one
/// write is enough.
List<String> adminFamiliesFor(
  Iterable<String> features, {
  String templateId = '',
}) {
  final ids = features.toSet();
  bool anyPrefix(String prefix) => ids.any((f) => f.startsWith(prefix));
  final families = <String>[
    if (anyPrefix('store_')) 'store-admin',
    if (anyPrefix('booking_')) 'booking-admin',
    // The restaurant catalog's own ids carry no family prefix.
    if (!anyPrefix('store_') &&
        (ids.contains('catalog') || ids.contains('cart') || ids.contains('orders')))
      'restaurant-admin',
  ];
  if (families.isEmpty) {
    // No feature names a family: fall back to the template's own, the same
    // one the server would answer for it.
    return [adminFamilyFor(templateId)];
  }
  return families;
}

/// Runs [call] on the first family the server accepts.
///
/// A family the app's features do not reach answers `403 FEATURE_NOT_ENABLED`
/// (or `403 NOT_APP_FAMILY` from an older server), so trying them in order is
/// safe: the next one is used and no call is made twice. Any other failure is
/// thrown as it came.
Future<T> onAdminFamily<T>(
  List<String> families,
  Future<T> Function(String family) call,
) async {
  assert(families.isNotEmpty, 'an app always answers on one family');
  ApiException? refused;
  for (final family in families) {
    try {
      return await call(family);
    } on ApiException catch (e) {
      // The server gates an admin family by the app's features, so the family
      // this app does not reach answers FEATURE_NOT_ENABLED (NOT_APP_FAMILY
      // before 21 Dec). Both mean "ask the next family"; anything else is a
      // real answer and is thrown as it came.
      if (e.code != 'FEATURE_NOT_ENABLED' && e.code != 'NOT_APP_FAMILY') {
        rethrow;
      }
      refused = e;
    }
  }
  throw refused!;
}
