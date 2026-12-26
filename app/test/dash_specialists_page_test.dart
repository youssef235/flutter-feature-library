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
    this.specialtyList = const [],
  });

  List<BookingSpecialist> items;
  List<BookingVenue> venueList;
  List<BookingSpecialty> specialtyList;
  final List<String> calls = [];

  @override
  Future<List<BookingSpecialist>> specialists(String appId) async {
    calls.add('list');
    return items;
  }

  @override
  Future<BookingSpecialist> createSpecialist(
    String appId, {
    required String name,
    required String title,
    required String venueId,
    required String specialtyId,
    required int yearsExperience,
  }) async {
    calls.add('create:$name:$title:$venueId:$specialtyId:$yearsExperience');
    final made = BookingSpecialist(
      id: 'p${items.length + 1}',
      name: name,
      title: title,
      venueId: venueId,
      specialtyId: specialtyId,
      rating: 0,
      yearsExperience: yearsExperience,
    );
    items = [...items, made];
    return made;
  }

  @override
  Future<BookingSpecialist> updateSpecialist(
    String appId,
    String specialistId, {
    String? name,
    String? title,
    String? venueId,
    String? specialtyId,
    int? yearsExperience,
  }) async {
    calls.add('update:$specialistId:$name:$yearsExperience');
    items = [
      for (final p in items)
        p.id == specialistId
            ? BookingSpecialist(
                id: p.id,
                name: name ?? p.name,
                title: title ?? p.title,
                venueId: venueId ?? p.venueId,
                specialtyId: specialtyId ?? p.specialtyId,
                rating: p.rating,
                yearsExperience: yearsExperience ?? p.yearsExperience,
              )
            : p,
    ];
    return items.firstWhere((p) => p.id == specialistId);
  }

  @override
  Future<void> deleteSpecialist(String appId, String specialistId) async {
    calls.add('delete:$specialistId');
    items = [
      for (final p in items)
        if (p.id != specialistId) p,
    ];
  }

  @override
  Future<List<BookingVenue>> venues(String appId) async => venueList;

  @override
  Future<List<BookingSpecialty>> specialties(String appId) async =>
      specialtyList;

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
    id: 's',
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
        child: DashSpecialistsAdminPage(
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

const _specialty = BookingSpecialty(id: 'sp1', name: 'كوافير', position: 1);

const _person = BookingSpecialist(
  id: 'p1',
  name: 'سارة',
  title: 'كوافيرة',
  venueId: 'v1',
  specialtyId: 'sp1',
  rating: 4.8,
  yearsExperience: 6,
);

void main() {
  testWidgets('a specialist names the branch, the specialty, the rating and '
      'the years', (tester) async {
    await tester.pumpWidget(
      _page(
        _Fake(
          items: const [_person],
          venueList: const [_venue],
          specialtyList: const [_specialty],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سارة'), findsOneWidget);
    expect(
      find.text('كوافيرة · فرع المهندسين · كوافير · ★ ٤.٨ · ٦ سنة خبرة'),
      findsOneWidget,
    );
  });

  testWidgets('adding a specialist picks the branch and the specialty', (
    tester,
  ) async {
    final api = _Fake(
      venueList: const [_venue],
      specialtyList: const [_specialty],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('specialist.field.name')),
      'منى',
    );
    await tester.enterText(
      find.byKey(const Key('specialist.field.title')),
      'كوافيرة',
    );
    await tester.enterText(find.byKey(const Key('specialist.field.years')), '3');
    await tester.tap(find.byKey(const Key('specialist.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create:منى:كوافيرة:v1:sp1:3'));
    expect(find.text('منى'), findsOneWidget);
  });

  testWidgets('no branch yet: adding says why instead of opening a dead form', (
    tester,
  ) async {
    final api = _Fake(specialtyList: const [_specialty]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('specialist.notice')), findsOneWidget);
    expect(api.calls, ['list']);
  });

  testWidgets('no specialty yet: adding says why too', (tester) async {
    final api = _Fake(venueList: const [_venue]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('specialist.notice')), findsOneWidget);
    expect(api.calls, ['list']);
  });

  testWidgets('years that are not a number never reach the server', (
    tester,
  ) async {
    final api = _Fake(
      venueList: const [_venue],
      specialtyList: const [_specialty],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('specialist.field.name')),
      'منى',
    );
    await tester.enterText(
      find.byKey(const Key('specialist.field.years')),
      'كتير',
    );
    await tester.tap(find.byKey(const Key('specialist.save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('specialist.dialog.problem')), findsOneWidget);
    expect(api.calls, ['list']);
  });

  testWidgets('the rating is shown as the server sent it, never as a field', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(
        _Fake(
          items: const [_person],
          venueList: const [_venue],
          specialtyList: const [_specialty],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.edit.p1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('specialist.dialog.rating')), findsOneWidget);
    expect(
      find.text('التقييم ٤.٨ من السيرفر، ولا يُعدَّل من هنا.'),
      findsOneWidget,
    );
  });

  testWidgets('editing sends the new years', (tester) async {
    final api = _Fake(
      items: const [_person],
      venueList: const [_venue],
      specialtyList: const [_specialty],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.edit.p1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('specialist.field.years')), '7');
    await tester.tap(find.byKey(const Key('specialist.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('update:p1:سارة:7'));
  });

  testWidgets('deleting asks first and then clears the row', (tester) async {
    final api = _Fake(
      items: const [_person],
      venueList: const [_venue],
      specialtyList: const [_specialty],
    );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('specialist.delete.p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('specialist.delete.confirm')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('delete:p1'));
    expect(find.text('لا يوجد أخصائيون على هذا التطبيق بعد.'), findsOneWidget);
  });
}
