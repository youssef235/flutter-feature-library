import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late BookingCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the home loads the design sections', () async {
    await cubit.load();
    expect(cubit.state.status, BookingCatalogStatus.ready);
    expect(cubit.state.home!.specialties, hasLength(4));
    expect(cubit.state.home!.featuredSpecialists, hasLength(3));
    expect(cubit.state.home!.nearbyVenues, hasLength(2));
    expect(cubit.state.home!.promo.title, 'خصم ٢٥٪ على أول حجز');
  });

  test('opening a service emits the event and preselects the design '
      'package', () async {
    final opened = expectLater(
      eventBus.on<BookingServiceOpened>(),
      emits(isA<BookingServiceOpened>()),
    );
    await cubit.openService('bsvc-haircut');
    await opened;
    expect(cubit.state.service!.packages, hasLength(3));
    expect(
      cubit.state.selectedPackageIndex,
      1,
      reason: 'the design preselects حلاقة + ذقن at ١٢٠ ج.م',
    );
  });

  test('اختار الموعد emits the selected package', () async {
    await cubit.openService('bsvc-haircut');
    cubit.selectPackage(2);
    final requested = expectLater(
      eventBus.on<BookingSlotSelectionRequested>(),
      emits(isA<BookingSlotSelectionRequested>()),
    );
    cubit.requestSlotSelection();
    await requested;
  });

  test('opening a specialist and booking emits both events', () async {
    final opened = expectLater(
      eventBus.on<BookingSpecialistOpened>(),
      emits(isA<BookingSpecialistOpened>()),
    );
    await cubit.openSpecialist('bsp-karem');
    await opened;
    expect(cubit.state.specialist!.reviews, hasLength(2));

    final booking = expectLater(
      eventBus.on<BookingWithSpecialistRequested>(),
      emits(isA<BookingWithSpecialistRequested>()),
    );
    cubit.requestBookingWithSpecialist();
    await booking;
  });

  test('the specialist CTA also requests slot selection for his first '
      'service', () async {
    await cubit.openSpecialist('bsp-karem');
    final slot = expectLater(
      eventBus.on<BookingSlotSelectionRequested>(),
      emits(
        isA<BookingSlotSelectionRequested>()
            .having((e) => e.serviceId, 'serviceId', 'bsvc-haircut')
            .having((e) => e.packageName, 'packageName', 'حلاقة + ذقن')
            .having((e) => e.durationMin, 'durationMin', 45)
            .having((e) => e.priceEgp, 'priceEgp', 120)
            .having((e) => e.venueName, 'venueName', 'صالون إليجانس')
            .having((e) => e.specialistName, 'specialistName', 'أ. كريم عادل'),
      ),
    );
    cubit.requestBookingWithSpecialist();
    await slot;
  });

  test('an unknown service id fails in place', () async {
    await cubit.openService('nope');
    expect(cubit.state.serviceStatus, BookingCatalogStatus.failure);
    expect(cubit.state.errorMessage, isNotEmpty);
  });
}
