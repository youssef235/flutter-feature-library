import 'package:app_core/app_core.dart';

import 'apps_api.dart';
import 'apps_store.dart';

/// A specialty the app offers, as the server publishes it: an id, the name the
/// owner typed, and the order number the server keeps.
class BookingSpecialty {
  const BookingSpecialty({
    required this.id,
    required this.name,
    required this.position,
  });

  final String id;
  final String name;

  /// The server's order number. Read only: the page never writes it.
  final int position;

  static BookingSpecialty fromJson(Map<String, dynamic> j) => BookingSpecialty(
    id: _str(j, 'id'),
    name: _str(j, 'name'),
    position: _int(j, 'position'),
  );
}

/// `GET/POST/PUT/DELETE /api/v1/booking-admin/{appId}/specialties`.
/// Every response is a bare array, never an `{items:...}` envelope.
abstract interface class BookingAdminApi {
  Future<List<BookingSpecialty>> specialties(String appId);

  Future<BookingSpecialty> createSpecialty(String appId, {required String name});

  Future<BookingSpecialty> renameSpecialty(
    String appId,
    String specialtyId, {
    required String name,
  });

  /// 204 on success; a 409 `SPECIALTY_IN_USE` when services still hang off it,
  /// raised as an [ApiException] carrying the server's own message.
  Future<void> deleteSpecialty(String appId, String specialtyId);
}

/// The real client.
final class HttpBookingAdminApi implements BookingAdminApi {
  HttpBookingAdminApi(this._client);

  final HttpApiClient _client;

  static String _base(String appId) =>
      '/api/v1/booking-admin/${Uri.encodeComponent(appId)}';

  @override
  Future<List<BookingSpecialty>> specialties(String appId) async =>
      _list(
        await _client.getJsonAny('${_base(appId)}/specialties'),
        BookingSpecialty.fromJson,
      );

  @override
  Future<BookingSpecialty> createSpecialty(
    String appId, {
    required String name,
  }) async => BookingSpecialty.fromJson(
    await _client.postJson(
      '${_base(appId)}/specialties',
      body: {'name': name},
    ),
  );

  @override
  Future<BookingSpecialty> renameSpecialty(
    String appId,
    String specialtyId, {
    required String name,
  }) async => BookingSpecialty.fromJson(
    await _client.putJson(
      '${_base(appId)}/specialties/${Uri.encodeComponent(specialtyId)}',
      body: {'name': name},
    ),
  );

  @override
  Future<void> deleteSpecialty(String appId, String specialtyId) =>
      _client.deleteVoid(
        '${_base(appId)}/specialties/${Uri.encodeComponent(specialtyId)}',
      );
}

/// The booking-admin endpoints over the dashboard's own client, so they carry
/// the same session token. Null when the store has no HTTP api (a memory-only
/// store in a test), so a page can say so instead of throwing.
BookingAdminApi? bookingApiOf(AppsStore store) {
  final api = store.api;
  return api is HttpAppsApi ? HttpBookingAdminApi(api.client) : null;
}

List<T> _list<T>(Object? body, T Function(Map<String, dynamic>) read) {
  if (body is! List) return const [];
  return [
    for (final row in body)
      if (row is Map<String, dynamic>) read(row),
  ];
}

String _str(Map<String, dynamic> j, String key) {
  final v = j[key];
  return v is String ? v : '';
}

int _int(Map<String, dynamic> j, String key) {
  final v = j[key];
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}
