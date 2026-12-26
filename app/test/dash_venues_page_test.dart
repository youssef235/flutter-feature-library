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

  List<BookingVenue> items;
  final List<String> calls = [];

  @override
  Future<List<BookingVenue>> venues(String appId) async {
    calls.add('list');
    return items;
  }

  @override
  Future<BookingVenue> createVenue(
    String appId, {
    required String name,
    required String tags,
    required int priceFrom,
    String? address,
    double? lat,
    double? lon,
  }) async {
    calls.add(
      'create:$name:$tags:${lat?.toStringAsFixed(2)}:'
      '${lon?.toStringAsFixed(2)}:$priceFrom',
    );
    calls.add('create-address:${address ?? ''}');
    final made = BookingVenue(
      id: 'v${items.length + 1}',
      name: name,
      tags: tags,
      distanceKm: 0,
    lat: lat,
    lon: lon,
      priceFrom: priceFrom,
      position: items.length + 1,
    );
    items = [...items, made];
    return made;
  }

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
  }) async {
    calls.add('update:$venueId:$name:$priceFrom');
    calls.add('update-address:${address ?? 'none'}');
    calls.add('update-clear-pin:$clearPin');
    items = [
      for (final v in items)
        v.id == venueId
            ? BookingVenue(
                id: v.id,
                name: name ?? v.name,
                tags: tags ?? v.tags,
                distanceKm: v.distanceKm,
                lat: lat ?? v.lat,
                lon: lon ?? v.lon,
                priceFrom: priceFrom ?? v.priceFrom,
                position: v.position,
              )
            : v,
    ];
    return items.firstWhere((v) => v.id == venueId);
  }

  @override
  Future<void> deleteVenue(String appId, String venueId) async {
    calls.add('delete:$venueId');
    items = [
      for (final v in items)
        if (v.id != venueId) v,
    ];
  }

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
        child: DashVenuesAdminPage(
          t: Dash.of(context),
          app: _app(),
          store: AppsStore.memory(api: MemoryAppsApi()),
          api: api,
        ),
      ),
    ),
  ),
);

BookingVenue _venue({
  String id = 'v1',
  String name = 'فرع المهندسين',
  String tags = 'موقف',
  String address = '',
  double? lat,
  double? lon,
  double km = 2.5,
  int price = 100,
}) => BookingVenue(
  address: address,
  lat: lat,
  lon: lon,
  id: id,
  name: name,
  tags: tags,
  distanceKm: km,
  priceFrom: price,
  position: 1,
);

void main() {
  testWidgets('a venue reads its tags, distance and price in Arabic digits', (
    tester,
  ) async {
    await tester.pumpWidget(_page(_Fake([_venue()])));
    await tester.pumpAndSettle();

    expect(find.text('فرع المهندسين'), findsOneWidget);
    expect(find.text('موقف · من غير موقع على الخريطة · من ١٠٠ ج'), findsOneWidget);
  });

  testWidgets('adding a venue sends its fields and the pin to the server', (
    tester,
  ) async {
    final api = _Fake(const []);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('venue.field.name')), 'فرع الدقي');
    await tester.enterText(find.byKey(const Key('venue.field.tags')), 'واي فاي');
    await tester.enterText(find.byKey(const Key('venue.field.price')), '80');
    await tester.tap(find.byKey(const Key('venue.map')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    final made = api.calls.firstWhere((c) => c.startsWith('create:'));
    expect(made, startsWith('create:فرع الدقي:واي فاي:30.0'));
    expect(made, endsWith(':80'));
    expect(made, isNot(contains('null')));
    expect(api.calls.last, 'list');
    expect(find.text('فرع الدقي'), findsOneWidget);
  });

  testWidgets('a row shows the address, and says so when there is none', (
    tester,
  ) async {
    final api = _Fake([
      _venue(id: 'v1', address: '١٢ ش التحرير، الدقي'),
      _venue(id: 'v2', name: 'فرع تاني'),
    ]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('venue.row.address.v1')), findsOneWidget);
    expect(find.text('١٢ ش التحرير، الدقي'), findsOneWidget);
    expect(find.text('لا يوجد عنوان'), findsOneWidget);
  });

  testWidgets('the address the owner types reaches the server', (
    tester,
  ) async {
    final api = _Fake(const []);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('venue.field.name')), 'فرع الدقي');
    await tester.enterText(
      find.byKey(const Key('venue.field.address')),
      '١٢ ش التحرير',
    );
    await tester.enterText(find.byKey(const Key('venue.field.price')), '80');
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create-address:١٢ ش التحرير'));
  });

  testWidgets('a venue with no pin is saved with no coordinates', (
    tester,
  ) async {
    final api = _Fake(const []);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('venue.field.name')), 'فرع');
    await tester.enterText(find.byKey(const Key('venue.field.price')), '50');
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create:فرع::null:null:50'));
  });

  testWidgets('editing opens with the venue filled in and saves the change', (
    tester,
  ) async {
    final api = _Fake([_venue()]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.edit.v1')));
    await tester.pumpAndSettle();
    expect(find.text('تعديل الفرع'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('venue.field.price')), '120');
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('update:v1:فرع المهندسين:120'));
    expect(find.text('موقف · من غير موقع على الخريطة · من ١٢٠ ج'), findsOneWidget);
  });

  testWidgets('editing without touching the address leaves it out of the body', (
    tester,
  ) async {
    final api = _Fake([_venue()]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.edit.v1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('venue.field.price')), '120');
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('update-address:none'));
  });

  testWidgets('clearing the address sends an empty value on purpose', (
    tester,
  ) async {
    final api = _Fake([_venue(address: '١٢ ش التحرير')]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.edit.v1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('venue.field.address')), '');
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('update-address:'));
  });

  testWidgets('clearing the pin sends it as cleared, not as untouched', (
    tester,
  ) async {
    final api = _Fake([_venue(lat: 30.04, lon: 31.23, address: '١٢ ش التحرير')]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.edit.v1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('venue.clear.pin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('venue.clear.pin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('venue.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('update-clear-pin:true'));
    // The address is a separate field: clearing the pin must not touch it.
    expect(api.calls, contains('update-address:none'));
  });

  testWidgets('deleting asks first, then removes the row', (tester) async {
    final api = _Fake([_venue()]);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('venue.delete.v1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('venue.delete.confirm')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('delete:v1'));
    expect(find.text('لا توجد فروع على هذا التطبيق بعد.'), findsOneWidget);
  });

  testWidgets('an empty list says so instead of a blank page', (tester) async {
    await tester.pumpWidget(_page(_Fake(const [])));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد فروع على هذا التطبيق بعد.'), findsOneWidget);
  });
}
