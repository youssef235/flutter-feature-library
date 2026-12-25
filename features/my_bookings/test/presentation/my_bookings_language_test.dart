import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late MyBookingsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = MyBookingsCubit(
      repository: FakeMyBookingsRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('my bookings speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the three tabs, the empty
    // state and every action on a card.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const MyBookingsScreen(
            config: MyBookingsConfig(),
            userId: 'u1',
            strings: MyBookingsStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('My bookings'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    for (final arabic in ['حجوزاتي', 'قادمة', 'سابقة']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
