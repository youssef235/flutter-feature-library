import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/booking_admin_api.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_apps_api.dart';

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
  @override
  Future<List<BookingSpecialty>> specialties(String appId) async => const [
    BookingSpecialty(id: 'sp1', name: 'كوافير', position: 0),
    BookingSpecialty(id: 'sp2', name: 'ميك أب', position: 1),
    BookingSpecialty(id: 'sp3', name: 'عناية بالبشرة', position: 2),
  ];

  @override
  Future<List<BookingVenue>> venues(String appId) async => const [
    BookingVenue(
      id: 'v1',
      name: 'فرع المهندسين',
      tags: 'باركنج · مكيف',
      distanceKm: 2.4,
      priceFrom: 150,
      position: 0,
    ),
    BookingVenue(
      id: 'v2',
      name: 'فرع مدينة نصر',
      tags: 'باركنج',
      distanceKm: 6.1,
      priceFrom: 120,
      position: 1,
    ),
  ];

  @override
  Future<List<BookingService>> services(String appId) async => const [
    BookingService(
      id: 's1',
      venueId: 'v1',
      title: 'قص وتصفيف',
      priceFrom: 250,
      durationMin: 45,
      description: '',
      specialistId: 'p1',
    ),
    BookingService(
      id: 's2',
      venueId: 'v1',
      title: 'ميك أب سواريه',
      priceFrom: 800,
      durationMin: 90,
      description: '',
      specialistId: 'p2',
    ),
    BookingService(
      id: 's3',
      venueId: 'v2',
      title: 'تنظيف بشرة',
      priceFrom: 400,
      durationMin: 60,
      description: '',
      specialistId: 'p3',
    ),
  ];

  @override
  Future<List<BookingSpecialist>> specialists(String appId) async => const [
    BookingSpecialist(
      id: 'p1',
      name: 'سارة عبد الله',
      title: 'كوافيرة',
      venueId: 'v1',
      specialtyId: 'sp1',
      rating: 4.8,
      yearsExperience: 6,
    ),
    BookingSpecialist(
      id: 'p2',
      name: 'منى فتحي',
      title: 'ميك أب أرتست',
      venueId: 'v1',
      specialtyId: 'sp2',
      rating: 4.6,
      yearsExperience: 9,
    ),
    BookingSpecialist(
      id: 'p3',
      name: 'هدى سامي',
      title: 'أخصائية بشرة',
      venueId: 'v2',
      specialtyId: 'sp3',
      rating: 4.9,
      yearsExperience: 4,
    ),
  ];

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
    address: address ?? '',
    distanceKm: 0,
    lat: lat,
    lon: lon,
    priceFrom: priceFrom,
    position: 0,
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
    position: 0,
  );

  @override
  Future<void> deleteVenue(String appId, String venueId) async {}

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

Future<void> _fonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = await File(p).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Alexandria', [
    'assets/fonts/Alexandria-SemiBold.ttf',
    'assets/fonts/Alexandria-Bold.ttf',
  ]);
  await load('IBMPlexSansArabic', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
  ]);
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load('MaterialIcons', [
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

/// The four bookings pages on their real address, `#/apps/<id>/<segment>`.
/// Run with `SHOTS=1 flutter test test/shots/booking_admin_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  testWidgets('the four bookings admin pages', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    MidnightThemeConfig.light = true;
    addTearDown(MidnightThemeConfig.reset);
    bookingApiOverride = _Fake();
    addTearDown(() => bookingApiOverride = null);

    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    final app = await tester.runAsync(
      () => store.create(
        name: 'صالون سارة',
        template: AppTemplate.bookings,
        components: const [
          'auth',
          'booking_catalog',
          'booking_branches',
          'my_bookings',
        ],
      ),
    );
    await tester.runAsync(() => store.load());

    Future<void> capture(String name) async {
      Directory('/tmp/shots').createSync(recursive: true);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData(format: ImageByteFormat.png);
        await File('/tmp/shots/$name.png').writeAsBytes(
          data!.buffer.asUint8List(),
        );
      });
    }

    for (final kind in const [
      StorePageKind.specialties,
      StorePageKind.venues,
      StorePageKind.services,
      StorePageKind.specialists,
    ]) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: Midnight.theme(MidnightTint.violet),
            home: DashStorePage(
              route: StoreRoute(app!.id, kind),
              store: store,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await capture('bookings_${kind.segment}');
    }
    store.dispose();
  });
}
