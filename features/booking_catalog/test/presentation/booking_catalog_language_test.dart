import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('the booking home speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the greeting, the section titles, the
    // search bar, the empty state and the bottom nav.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: BookingHomeScreen(
            config: const BookingCatalogConfig(),
            clock: () => DateTime(2026, 12, 7, 9),
            strings: BookingCatalogStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('What are you booking today?'), findsOneWidget);
    expect(find.text('Specialities'), findsOneWidget);
    for (final arabic in ['صباح الخير', 'التخصصات', 'حجوزاتي']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
