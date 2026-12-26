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
  _Fake({
    this.items = const [],
    this.venueList = const [],
    this.specialistList = const [],
  });

  List<BookingService> items;
  List<BookingVenue> venueList;
  List<BookingSpecialist> specialistList;
  final List<String> calls = [];

  @override
  Future<List<BookingService>> services(String appId) async {
    calls.add('list');
    return items;
  }

  @override
  Future<BookingService> createService(
    String appId, {
    required String venueId,
    required String title,
    required int priceFrom,
    required int durationMin,
    required String description,
    required String specialistId,
  }) async {
    calls.add('create:$venueId:$title:$priceFrom:$durationMin:$specialistId');
    final made = BookingService(
      id: 's${items.length + 1}',
      venueId: venueId,
      title: title,
      priceFrom: priceFrom,
      durationMin: durationMin,
      description: description,
      specialistId: specialistId,
    );
    items = [...items, made];
    return made;
  }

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
  }) async {
    calls.add('update:$serviceId:$title:$priceFrom');
    items = [
      for (final s in items)
        s.id == serviceId
            ? BookingService(
                id: s.id,
                venueId: venueId ?? s.venueId,
                title: title ?? s.title,
                priceFrom: priceFrom ?? s.priceFrom,
                durationMin: durationMin ?? s.durationMin,
                description: description ?? s.description,
                specialistId: specialistId ?? s.specialistId,
              )
            : s,
    ];
    return items.firstWhere((s) => s.id == serviceId);
  }

  @override
  Future<void> deleteService(String appId, String serviceId) async {
    calls.add('delete:$serviceId');
    items = [
      for (final s in items)
        if (s.id != serviceId) s,
    ];
  }

  @override
  Future<List<BookingVenue>> venues(String appId) async => venueList;

  @override
  Future<List<BookingSpecialist>> specialists(String appId) async =>
      specialistList;

  @override
  Future<BookingSpecialist> createSpecialist(
    String appId, {
    required String name,
    required String title,
    required String venueId,
    required String specialtyId,
    required int yearsExperience,
  }) async => BookingSpecialist(
    id: 'p',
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

  @override
  Future<List<BookingSpecialty>> specialties(String appId) async => const [];

  @override
  Future<BookingSpecialty> createSpecialty(
    String appId, {
    required String name,
  }) async => BookingSpecialty(id: 'x', name: name, position: 0);

  @override
  Future<BookingSpecialty> renameSpecialty(
    String appId,
    String specialtyId, {
    required String name,
  }) async => BookingSpecialty(id: specialtyId, name: name, position: 0);

  @override
  Future<void> deleteSpecialty(String appId, String specialtyId) async {}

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
    id: 'v',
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
        child: DashServicesAdminPage(
          t: Dash.of(context),
          app: _app(),
          store: AppsStore.memory(api: MemoryAppsApi()),
          api: api,
        ),
      ),
    ),
  ),
);

const _venue = BookingVenue(
  id: 'v1',
  name: 'فرع المهندسين',
  tags: '',
  distanceKm: 2,
  priceFrom: 100,
  position: 1,
);

const _specialist = BookingSpecialist(
  id: 'p1',
  name: 'سارة',
  title: 'كوافيرة',
  venueId: 'v1',
  specialtyId: 'sp1',
  rating: 4.8,
  yearsExperience: 6,
);

const _service = BookingService(
  id: 's1',
  venueId: 'v1',
  title: 'قص شعر',
  priceFrom: 150,
  durationMin: 45,
  description: '',
  specialistId: 'p1',
);

void main() {
  testWidgets('a service names its branch, price, minutes and specialist', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(
        _Fake(
          items: const [_service],
          venueList: const [_venue],
          specialistList: const [_specialist],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('قص شعر'), findsOneWidget);
    expect(
      find.text('فرع المهندسين · ١٥٠ ج · ٤٥ دقيقة · سارة'),
      findsOneWidget,
    );
  });

  testWidgets('adding a service picks the branch and the specialist', (
    tester,
  ) async {
    final api = _Fake(
      venueList: const [_venue],
      specialistList: const [_specialist],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service.field.title')), 'صبغة');
    await tester.enterText(find.byKey(const Key('service.field.price')), '200');
    await tester.enterText(find.byKey(const Key('service.field.minutes')), '60');
    await tester.tap(find.byKey(const Key('service.field.specialist')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سارة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('service.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create:v1:صبغة:200:60:p1'));
    expect(find.text('صبغة'), findsOneWidget);
  });

  testWidgets('no branch yet: adding says why instead of opening a dead form', (
    tester,
  ) async {
    final api = _Fake();
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service.add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('service.notice')), findsOneWidget);
    expect(api.calls, ['list']);
  });

  testWidgets('a price that is not a number never reaches the server', (
    tester,
  ) async {
    final api = _Fake(venueList: const [_venue]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service.field.title')), 'صبغة');
    await tester.enterText(find.byKey(const Key('service.field.price')), 'غالي');
    await tester.enterText(find.byKey(const Key('service.field.minutes')), '60');
    await tester.tap(find.byKey(const Key('service.save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('service.dialog.problem')), findsOneWidget);
    expect(api.calls, ['list']);
  });

  testWidgets('editing sends the new title and price', (tester) async {
    final api = _Fake(
      items: const [_service],
      venueList: const [_venue],
      specialistList: const [_specialist],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service.edit.s1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service.field.price')), '180');
    await tester.tap(find.byKey(const Key('service.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('update:s1:قص شعر:180'));
  });

  testWidgets('deleting asks first and then clears the row', (tester) async {
    final api = _Fake(
      items: const [_service],
      venueList: const [_venue],
      specialistList: const [_specialist],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service.delete.s1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('service.delete.confirm')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('delete:s1'));
    expect(find.text('لا توجد خدمات على هذا التطبيق بعد.'), findsOneWidget);
  });
}
