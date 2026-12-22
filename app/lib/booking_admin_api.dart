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

/// A branch the app serves from: its name, the tags the owner typed, how far
/// it is, and the price it starts from.
class BookingVenue {
  const BookingVenue({
    required this.id,
    required this.name,
    required this.tags,
    required this.distanceKm,
    required this.priceFrom,
    required this.position,
    this.address = '',
    this.lat,
    this.lon,
  });

  final String id;
  final String name;
  final String tags;

  /// The street the owner typed for this branch. Empty until the owner writes
  /// one; the customer app prints it as the branch address, so an empty value
  /// is left out there instead of showing the tags in its place.
  final String address;

  /// The old hand-typed distance. The customer-facing list computes the real
  /// one from the pin, so this is only kept for older rows.
  final double distanceKm;
  final int priceFrom;

  /// The pin the owner dropped on the map. Null until a branch is placed.
  final double? lat;
  final double? lon;

  /// The server's order number. Read only.
  final int position;

  static BookingVenue fromJson(Map<String, dynamic> j) => BookingVenue(
    id: _str(j, 'id'),
    name: _str(j, 'name'),
    tags: _str(j, 'tags'),
    address: _str(j, 'address'),
    distanceKm: _dbl(j, 'distanceKm'),
    priceFrom: _int(j, 'priceFrom'),
    position: _int(j, 'position'),
    lat: _dblOrNull(j, 'lat'),
    lon: _dblOrNull(j, 'lon'),
  );
}

/// A service the customer books: which branch serves it, what it costs, how
/// long it takes and who does it.
class BookingService {
  const BookingService({
    required this.id,
    required this.venueId,
    required this.title,
    required this.priceFrom,
    required this.durationMin,
    required this.description,
    required this.specialistId,
  });

  final String id;
  final String venueId;
  final String title;
  final int priceFrom;
  final int durationMin;
  final String description;
  final String specialistId;

  static BookingService fromJson(Map<String, dynamic> j) => BookingService(
    id: _str(j, 'id'),
    venueId: _str(j, 'venueId'),
    title: _str(j, 'title'),
    priceFrom: _int(j, 'priceFrom'),
    durationMin: _int(j, 'durationMin'),
    description: _str(j, 'description'),
    specialistId: _str(j, 'specialistId'),
  );
}

/// A person who does the service. `rating` comes back from the server and is
/// never written.
class BookingSpecialist {
  const BookingSpecialist({
    required this.id,
    required this.name,
    required this.title,
    required this.venueId,
    required this.specialtyId,
    required this.rating,
    required this.yearsExperience,
  });

  final String id;
  final String name;
  final String title;
  final String venueId;
  final String specialtyId;
  final double rating;
  final int yearsExperience;

  static BookingSpecialist fromJson(Map<String, dynamic> j) =>
      BookingSpecialist(
        id: _str(j, 'id'),
        name: _str(j, 'name'),
        title: _str(j, 'title'),
        venueId: _str(j, 'venueId'),
        specialtyId: _str(j, 'specialtyId'),
        rating: _dbl(j, 'rating'),
        yearsExperience: _int(j, 'yearsExperience'),
      );
}

/// The owner's payment settings for the booking app.
class BookingSettingsView {
  const BookingSettingsView({
    required this.depositEnabled,
    required this.depositPercent,
  });

  /// When off, the app confirms bookings with no payment at all.
  final bool depositEnabled;

  /// The deposit as a percentage of the price, 0..100.
  final int depositPercent;

  static BookingSettingsView fromJson(Map<String, dynamic> j) =>
      BookingSettingsView(
        depositEnabled: j['depositEnabled'] as bool? ?? true,
        depositPercent: _int(j, 'depositPercent'),
      );
}

/// One customer's chat with the venue, as the owner's dashboard lists it.
class BookingChatSummary {
  const BookingChatSummary({
    required this.userId,
    required this.lastFrom,
    required this.lastText,
    required this.lastTime,
    required this.messages,
  });

  final String userId;

  /// "user" or "venue": who wrote the last message.
  final String lastFrom;
  final String lastText;
  final String lastTime;

  /// How many messages the thread holds.
  final int messages;

  static BookingChatSummary fromJson(Map<String, dynamic> j) =>
      BookingChatSummary(
        userId: _str(j, 'userId'),
        lastFrom: j['lastFrom'] as String? ?? '',
        lastText: j['lastText'] as String? ?? '',
        lastTime: j['lastTime'] as String? ?? '',
        messages: _int(j, 'messages'),
      );
}

/// One message in a customer's chat.
class BookingChatMessage {
  const BookingChatMessage({
    required this.id,
    required this.fromUser,
    required this.text,
    required this.timeLabel,
  });

  final String id;

  /// True when the customer wrote it, false when the venue did.
  final bool fromUser;
  final String text;
  final String timeLabel;

  static BookingChatMessage fromJson(Map<String, dynamic> j) =>
      BookingChatMessage(
        id: _str(j, 'id'),
        fromUser: (j['from'] as String? ?? '') == 'user',
        text: j['text'] as String? ?? '',
        timeLabel: j['timeLabel'] as String? ?? '',
      );
}

/// One customer's reminder switches.
class BookingReminderPrefs {
  const BookingReminderPrefs({
    required this.userId,
    required this.dayBefore,
    required this.twoHours,
    required this.travelAlert,
  });

  final String userId;
  final bool dayBefore;
  final bool twoHours;
  final bool travelAlert;

  static BookingReminderPrefs fromJson(Map<String, dynamic> j) =>
      BookingReminderPrefs(
        userId: _str(j, 'userId'),
        dayBefore: j['dayBefore'] as bool? ?? false,
        twoHours: j['twoHours'] as bool? ?? false,
        travelAlert: j['travelAlert'] as bool? ?? false,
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

  Future<List<BookingVenue>> venues(String appId);

  Future<BookingVenue> createVenue(
    String appId, {
    required String name,
    required String tags,
    required int priceFrom,
    String? address,
    double? lat,
    double? lon,
  });

  /// A partial body: whatever is null stays as the server has it.
  Future<BookingVenue> updateVenue(
    String appId,
    String venueId, {
    String? name,
    String? tags,
    int? priceFrom,
    String? address,
    double? lat,
    double? lon,
    bool clearPin = false,
  });

  Future<void> deleteVenue(String appId, String venueId);

  Future<List<BookingService>> services(String appId);

  Future<BookingService> createService(
    String appId, {
    required String venueId,
    required String title,
    required int priceFrom,
    required int durationMin,
    required String description,
    required String specialistId,
  });

  /// A partial body: whatever is null stays as the server has it.
  Future<BookingService> updateService(
    String appId,
    String serviceId, {
    String? venueId,
    String? title,
    int? priceFrom,
    int? durationMin,
    String? description,
    String? specialistId,
  });

  Future<void> deleteService(String appId, String serviceId);

  Future<List<BookingSpecialist>> specialists(String appId);

  /// `rating` is never sent: the server returns it and decides it.
  Future<BookingSpecialist> createSpecialist(
    String appId, {
    required String name,
    required String title,
    required String venueId,
    required String specialtyId,
    required int yearsExperience,
  });

  Future<BookingSpecialist> updateSpecialist(
    String appId,
    String specialistId, {
    String? name,
    String? title,
    String? venueId,
    String? specialtyId,
    int? yearsExperience,
  });

  Future<void> deleteSpecialist(String appId, String specialistId);

  /// `GET /api/v1/booking-admin/{appId}/settings`.
  Future<BookingSettingsView> settings(String appId);

  /// `PUT /api/v1/booking-admin/{appId}/settings`; a partial body.
  Future<BookingSettingsView> saveSettings(
    String appId, {
    bool? depositEnabled,
    int? depositPercent,
  });

  /// `GET /api/v1/booking-admin/{appId}/chats`.
  Future<List<BookingChatSummary>> chats(String appId);

  /// `GET /api/v1/booking-admin/{appId}/chats/{userId}`.
  Future<List<BookingChatMessage>> chatThread(String appId, String userId);

  /// `POST /api/v1/booking-admin/{appId}/chats/{userId}` with `{"text": ...}`;
  /// the server answers 201 with the venue's message.
  Future<BookingChatMessage> sendChatMessage(
    String appId,
    String userId, {
    required String text,
  });

  /// `GET /api/v1/booking-admin/{appId}/reminders`.
  Future<List<BookingReminderPrefs>> reminders(String appId);

  /// `PUT /api/v1/booking-admin/{appId}/reminders/{userId}`; a partial body.
  Future<BookingReminderPrefs> saveReminder(
    String appId,
    String userId, {
    bool? dayBefore,
    bool? twoHours,
    bool? travelAlert,
  });
}

/// The real client.
final class HttpBookingAdminApi implements BookingAdminApi {
  HttpBookingAdminApi(this._client);

  final HttpApiClient _client;

  static String _base(String appId) =>
      '/api/v1/booking-admin/${Uri.encodeComponent(appId)}';

  @override
  Future<BookingSettingsView> settings(String appId) async =>
      BookingSettingsView.fromJson(
        await _client.getJson('${_base(appId)}/settings'),
      );

  @override
  Future<BookingSettingsView> saveSettings(
    String appId, {
    bool? depositEnabled,
    int? depositPercent,
  }) async => BookingSettingsView.fromJson(
    await _client.putJson(
      '${_base(appId)}/settings',
      body: {
        'depositEnabled': ?depositEnabled,
        'depositPercent': ?depositPercent,
      },
    ),
  );

  @override
  Future<List<BookingChatSummary>> chats(String appId) async => _list(
    await _client.getJsonAny('${_base(appId)}/chats'),
    BookingChatSummary.fromJson,
  );

  @override
  Future<List<BookingChatMessage>> chatThread(
    String appId,
    String userId,
  ) async => _list(
    await _client.getJsonAny(
      '${_base(appId)}/chats/${Uri.encodeComponent(userId)}',
    ),
    BookingChatMessage.fromJson,
  );

  @override
  Future<BookingChatMessage> sendChatMessage(
    String appId,
    String userId, {
    required String text,
  }) async => BookingChatMessage.fromJson(
    await _client.postJson(
      '${_base(appId)}/chats/${Uri.encodeComponent(userId)}',
      body: {'text': text},
    ),
  );

  @override
  Future<List<BookingReminderPrefs>> reminders(String appId) async => _list(
    await _client.getJsonAny('${_base(appId)}/reminders'),
    BookingReminderPrefs.fromJson,
  );

  @override
  Future<BookingReminderPrefs> saveReminder(
    String appId,
    String userId, {
    bool? dayBefore,
    bool? twoHours,
    bool? travelAlert,
  }) async => BookingReminderPrefs.fromJson(
    await _client.putJson(
      '${_base(appId)}/reminders/${Uri.encodeComponent(userId)}',
      body: {
        'dayBefore': ?dayBefore,
        'twoHours': ?twoHours,
        'travelAlert': ?travelAlert,
      },
    ),
  );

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

  @override
  Future<List<BookingVenue>> venues(String appId) async => _list(
    await _client.getJsonAny('${_base(appId)}/venues'),
    BookingVenue.fromJson,
  );

  @override
  Future<BookingVenue> createVenue(
    String appId, {
    required String name,
    required String tags,
    required int priceFrom,
    String? address,
    double? lat,
    double? lon,
  }) async => BookingVenue.fromJson(
    await _client.postJson(
      '${_base(appId)}/venues',
      body: {
        'name': name,
        'tags': tags,
        'priceFrom': priceFrom,
        // Optional: a server that does not take an address yet simply ignores
        // it, and the branch keeps the address it already had.
        'address': ?address,
        'lat': ?lat,
        'lon': ?lon,
      },
    ),
  );

  @override
  Future<BookingVenue> updateVenue(
    String appId,
    String venueId, {
    String? name,
    String? tags,
    int? priceFrom,
    String? address,
    double? lat,
    double? lon,
    bool clearPin = false,
  }) async => BookingVenue.fromJson(
    await _client.putJson(
      '${_base(appId)}/venues/${Uri.encodeComponent(venueId)}',
      body: {
        'name': ?name,
        'tags': ?tags,
        'priceFrom': ?priceFrom,
        'address': ?address,
        // A null here means «leave it as it is»; clearing a dropped pin needs
        // the key present with a null value, or the old pin stays on the map.
        if (clearPin) 'lat': null,
        if (clearPin) 'lon': null,
        'lat': ?lat,
        'lon': ?lon,
      },
    ),
  );

  @override
  Future<void> deleteVenue(String appId, String venueId) => _client.deleteVoid(
    '${_base(appId)}/venues/${Uri.encodeComponent(venueId)}',
  );

  @override
  Future<List<BookingService>> services(String appId) async => _list(
    await _client.getJsonAny('${_base(appId)}/services'),
    BookingService.fromJson,
  );

  @override
  Future<BookingService> createService(
    String appId, {
    required String venueId,
    required String title,
    required int priceFrom,
    required int durationMin,
    required String description,
    required String specialistId,
  }) async => BookingService.fromJson(
    await _client.postJson(
      '${_base(appId)}/services',
      body: {
        'venueId': venueId,
        'title': title,
        'priceFrom': priceFrom,
        'durationMin': durationMin,
        'description': description,
        'specialistId': specialistId,
      },
    ),
  );

  @override
  Future<BookingService> updateService(
    String appId,
    String serviceId, {
    String? venueId,
    String? title,
    int? priceFrom,
    int? durationMin,
    String? description,
    String? specialistId,
  }) async => BookingService.fromJson(
    await _client.putJson(
      '${_base(appId)}/services/${Uri.encodeComponent(serviceId)}',
      body: {
        'venueId': ?venueId,
        'title': ?title,
        'priceFrom': ?priceFrom,
        'durationMin': ?durationMin,
        'description': ?description,
        'specialistId': ?specialistId,
      },
    ),
  );

  @override
  Future<void> deleteService(String appId, String serviceId) =>
      _client.deleteVoid(
        '${_base(appId)}/services/${Uri.encodeComponent(serviceId)}',
      );

  @override
  Future<List<BookingSpecialist>> specialists(String appId) async => _list(
    await _client.getJsonAny('${_base(appId)}/specialists'),
    BookingSpecialist.fromJson,
  );

  @override
  Future<BookingSpecialist> createSpecialist(
    String appId, {
    required String name,
    required String title,
    required String venueId,
    required String specialtyId,
    required int yearsExperience,
  }) async => BookingSpecialist.fromJson(
    await _client.postJson(
      '${_base(appId)}/specialists',
      body: {
        'name': name,
        'title': title,
        'venueId': venueId,
        'specialtyId': specialtyId,
        'yearsExperience': yearsExperience,
      },
    ),
  );

  @override
  Future<BookingSpecialist> updateSpecialist(
    String appId,
    String specialistId, {
    String? name,
    String? title,
    String? venueId,
    String? specialtyId,
    int? yearsExperience,
  }) async => BookingSpecialist.fromJson(
    await _client.putJson(
      '${_base(appId)}/specialists/${Uri.encodeComponent(specialistId)}',
      body: {
        'name': ?name,
        'title': ?title,
        'venueId': ?venueId,
        'specialtyId': ?specialtyId,
        'yearsExperience': ?yearsExperience,
      },
    ),
  );

  @override
  Future<void> deleteSpecialist(String appId, String specialistId) =>
      _client.deleteVoid(
        '${_base(appId)}/specialists/${Uri.encodeComponent(specialistId)}',
      );
}

/// Set only by a shot or test harness; a real build leaves it null.
BookingAdminApi? bookingApiOverride;

/// The booking-admin endpoints over the dashboard's own client, so they carry
/// the same session token. Null when the store has no HTTP api (a memory-only
/// store in a test), so a page can say so instead of throwing.
BookingAdminApi? bookingApiOf(AppsStore store) {
  // A shot or test harness swaps the real client here. Null in a real build,
  // which reads the app's own connection.
  final override = bookingApiOverride;
  if (override != null) return override;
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

double? _dblOrNull(Map<String, dynamic> j, String key) {
  final v = j[key];
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

double _dbl(Map<String, dynamic> j, String key) {
  final v = j[key];
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

int _int(Map<String, dynamic> j, String key) {
  final v = j[key];
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}
