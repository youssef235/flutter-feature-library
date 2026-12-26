import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/booking_admin_api.dart';
import 'package:banna_app/ui/dash/booking_admin_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

class _Fake implements BookingAdminApi {

  @override
  Future<List<BookingChatSummary>> chats(String appId) async => const [];

  @override
  Future<List<BookingChatMessage>> chatThread(
    String appId,
    String userId,
  ) async => const [];

  @override
  Future<BookingChatMessage> sendChatMessage(
    String appId,
    String userId, {
    required String text,
  }) async => BookingChatMessage(
    id: 'm1',
    fromUser: false,
    text: text,
    timeLabel: '',
  );

  @override
  Future<List<BookingReminderPrefs>> reminders(String appId) async => const [];

  @override
  Future<BookingReminderPrefs> saveReminder(
    String appId,
    String userId, {
    bool? dayBefore,
    bool? twoHours,
    bool? travelAlert,
  }) async => BookingReminderPrefs(
    userId: userId,
    dayBefore: dayBefore ?? false,
    twoHours: twoHours ?? false,
    travelAlert: travelAlert ?? false,
  );

  @override
  Future<BookingSettingsView> settings(String appId) async =>
      const BookingSettingsView(depositEnabled: true, depositPercent: 25);

  @override
  Future<BookingSettingsView> saveSettings(
    String appId, {
    bool? depositEnabled,
    int? depositPercent,
  }) async => BookingSettingsView(
    depositEnabled: depositEnabled ?? true,
    depositPercent: depositPercent ?? 25,
  );
  _Fake(this.items);

  List<BookingSpecialty> items;
  final List<String> calls = [];

  /// Thrown by the next call when set, once.
  Object? failOnce;

  void _maybeFail() {
    final e = failOnce;
    if (e != null) {
      failOnce = null;
      throw e;
    }
  }

  @override
  Future<List<BookingSpecialty>> specialties(String appId) async {
    calls.add('list');
    _maybeFail();
    return items;
  }

  @override
  Future<BookingSpecialty> createSpecialty(
    String appId, {
    required String name,
  }) async {
    calls.add('create:$name');
    _maybeFail();
    final made = BookingSpecialty(
      id: 'sp${items.length + 1}',
      name: name,
      position: items.length + 1,
    );
    items = [...items, made];
    return made;
  }

  @override
  Future<BookingSpecialty> renameSpecialty(
    String appId,
    String specialtyId, {
    required String name,
  }) async {
    calls.add('rename:$specialtyId:$name');
    _maybeFail();
    items = [
      for (final s in items)
        s.id == specialtyId
            ? BookingSpecialty(id: s.id, name: name, position: s.position)
            : s,
    ];
    return items.firstWhere((s) => s.id == specialtyId);
  }

  @override
  Future<void> deleteSpecialty(String appId, String specialtyId) async {
    calls.add('delete:$specialtyId');
    _maybeFail();
    items = [
      for (final s in items)
        if (s.id != specialtyId) s,
    ];
  }

  // The venues side of the same client, unused by these tests.
  @override
  Future<List<BookingVenue>> venues(String appId) async => const [];

  @override
  Future<BookingVenue> createVenue(
    String appId, {
    required String name,
    required String tags,
    required int priceFrom,
    String? address,
    double? lat,
    double? lon,
  }) async => BookingVenue(
    id: 'v1',
    name: name,
    tags: tags,
    distanceKm: 0,
    lat: lat,
    lon: lon,
    priceFrom: priceFrom,
    position: 1,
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
  }) async => BookingVenue(
    id: venueId,
    name: name ?? '',
    tags: tags ?? '',
    distanceKm: 0,
    priceFrom: priceFrom ?? 0,
    position: 1,
  );

  @override
  Future<void> deleteVenue(String appId, String venueId) async {}

  @override
  Future<BookingSpecialist> createSpecialist(
    String appId, {
    required String name,
    required String title,
    required String venueId,
    required String specialtyId,
    required int yearsExperience,
  }) async => BookingSpecialist(
    id: 'p${name.length}',
    name: name,
    title: title,
    venueId: venueId,
    specialtyId: specialtyId,
    rating: 0,
    yearsExperience: yearsExperience,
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
  }) async => BookingSpecialist(
    id: specialistId,
    name: name ?? '',
    title: title ?? '',
    venueId: venueId ?? '',
    specialtyId: specialtyId ?? '',
    rating: 0,
    yearsExperience: yearsExperience ?? 0,
  );

  @override
  Future<void> deleteSpecialist(String appId, String specialistId) async {}
  // The services side of the same client, unused by these tests.
  @override
  Future<List<BookingService>> services(String appId) async => const [];

  @override
  Future<BookingService> createService(
    String appId, {
    required String venueId,
    required String title,
    required int priceFrom,
    required int durationMin,
    required String description,
    required String specialistId,
  }) async => BookingService(
    id: 'sv1',
    venueId: venueId,
    title: title,
    priceFrom: priceFrom,
    durationMin: durationMin,
    description: description,
    specialistId: specialistId,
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
  }) async => BookingService(
    id: serviceId,
    venueId: venueId ?? '',
    title: title ?? '',
    priceFrom: priceFrom ?? 0,
    durationMin: durationMin ?? 0,
    description: description ?? '',
    specialistId: specialistId ?? '',
  );

  @override
  Future<void> deleteService(String appId, String serviceId) async {}

  @override
  Future<List<BookingSpecialist>> specialists(String appId) async => const [];
}

AppProject _app() => AppProject(
  id: 'app-1',
  name: 'صالون سارة',
  templateId: 'bookings',
  components: const ['booking_catalog', 'my_bookings'],
  createdAt: 0,
);

Widget _page(_Fake api) => MaterialApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: SingleChildScrollView(
        child: DashSpecialtiesAdminPage(
          t: Dash.of(context),
          app: _app(),
          store: AppsStore.memory(api: MemoryAppsApi()),
          api: api,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('the list shows the names the server sent', (tester) async {
    final api = _Fake(const [
      BookingSpecialty(id: 'sp1', name: 'قص شعر', position: 1),
      BookingSpecialty(id: 'sp2', name: 'صبغة', position: 2),
    ]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(api.calls, ['list']);
    expect(find.text('قص شعر'), findsOneWidget);
    expect(find.text('صبغة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty list says so instead of a blank page', (tester) async {
    await tester.pumpWidget(_page(_Fake(const [])));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد تخصصات على هذا التطبيق بعد.'), findsOneWidget);
  });

  testWidgets('adding sends the typed name and reloads the list', (
    tester,
  ) async {
    final api = _Fake(const []);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('specialty.name.field')),
      'مكياج',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('specialty.add')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create:مكياج'));
    expect(api.calls.last, 'list');
    expect(find.text('مكياج'), findsOneWidget);
  });

  testWidgets('renaming goes through the dialog to the server', (tester) async {
    final api = _Fake(const [
      BookingSpecialty(id: 'sp1', name: 'قص شعر', position: 1),
    ]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialty.rename.sp1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('specialty.rename.field')),
      'قص وتصفيف',
    );
    await tester.tap(find.byKey(const Key('specialty.rename.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('rename:sp1:قص وتصفيف'));
    expect(find.text('قص وتصفيف'), findsOneWidget);
  });

  testWidgets('a refused delete shows the server sentence, keeps the row', (
    tester,
  ) async {
    final api = _Fake(const [
      BookingSpecialty(id: 'sp1', name: 'قص شعر', position: 1),
    ]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    api.failOnce = const ApiException(
      'التخصص عليه خدمات، مش هينفع يتمسح.',
      statusCode: 409,
      code: 'SPECIALTY_IN_USE',
    );
    await tester.tap(find.byKey(const Key('specialty.delete.sp1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('specialty.delete.confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('specialty.notice')), findsOneWidget);
    expect(find.text('قص شعر'), findsOneWidget);
  });

  testWidgets('a failed list offers a retry', (tester) async {
    final api = _Fake(const [])..failOnce = Exception('boom');
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('جرّب مجددًا'), findsOneWidget);
  });
}
