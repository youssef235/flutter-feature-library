import 'package:app_core/app_core.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_booking_reminders/src/presentation/widgets/reminders_format.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingRemindersCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingRemindersCubit(
      repository: FakeBookingRemindersRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the reminders screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the count, the «قريبًا» tag
    // and the upcoming-bookings heading.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingRemindersScreen(
            config: BookingRemindersConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Appointment reminders'), findsOneWidget);
    for (final arabic in ['تذكيرات المواعيد', 'قريبًا', 'حجوزاتك الجاية']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
    // The reminder options' own titles come from the dashboard's data, so they
    // keep whatever the owner wrote; the screen's own words are checked above.
  });

  test('the count label follows the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(remindersCountLabel(1), '1 reminder');
    expect(remindersCountLabel(3), '3 reminders');

    AppMoney.apply(languageCode: 'ar');
    expect(remindersCountLabel(1), '١ تذكير');
    expect(remindersCountLabel(3), '٣ تذكيرات');
  });
}
