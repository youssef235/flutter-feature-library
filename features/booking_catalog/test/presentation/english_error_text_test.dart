import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// A repository throws a code and its own Arabic sentence, because the
/// backend answers in Arabic. An English app must draw its own words instead.
void main() {
  late EventBus bus;
  late BookingCatalogCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
  });

  tearDown(() {
    AppMoney.reset();
    cubit.close();
  });

  test('an English app reads its own words for a place the server removed',
      () async {
    AppMoney.apply(languageCode: 'en');

    await cubit.openVenue('no-such-venue');

    expect(cubit.state.errorMessage, BookingCatalogStrings.en.notFound);
    expect(cubit.state.errorMessage, 'That place is gone or was removed.');
  });

  test('an Arabic app keeps the repository sentence letter for letter',
      () async {
    await cubit.openVenue('no-such-venue');

    expect(cubit.state.errorMessage, 'هذا المكان غير موجود أو أُزيل.');
  });
}
