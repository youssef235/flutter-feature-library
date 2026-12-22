import 'package:app_core/app_core.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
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

  test('config defaults and fromMap', () {
    expect(const BookingRemindersConfig().travelAlertEnabled, isTrue);
    expect(
      BookingRemindersConfig.fromMap(const {
        'travel_alert_enabled': 'no',
      }).travelAlertEnabled,
      isFalse,
    );
    expect(
      () => BookingRemindersConfig.fromMap(const {'travel_alert_enabled': 'x'}),
      throwsArgumentError,
    );
  });

  test('DTO parses the backend shape', () {
    final dto = RemindersDto.fromJson({
      'enabledCount': 1,
      'options': [
        {
          'key': 'dayBefore',
          'title': 't',
          'channel': 'c',
          'description': 'd',
          'enabled': true,
        },
      ],
    });
    expect(dto.view.isEnabled('dayBefore'), isTrue);
    expect(dto.view.isEnabled('twoHours'), isFalse);
  });

  test(
    'a reminder the server does not mark available reads as not available',
    () {
      final dto = RemindersDto.fromJson({
        'enabledCount': 1,
        'options': [
          {
            'key': 'travelAlert',
            'title': 't',
            'channel': 'c',
            'description': 'd',
            'enabled': true,
          },
        ],
      });
      // No `available` in the payload: the safe direction is «مش متاح», so the
      // card is drawn without a switch.
      expect(dto.view.options.single.available, isFalse);
      final marked = RemindersDto.fromJson({
        'enabledCount': 1,
        'options': [
          {
            'key': 'travelAlert',
            'title': 't',
            'channel': 'c',
            'description': 'd',
            'enabled': true,
            'available': true,
          },
        ],
      });
      expect(marked.view.options.single.available, isTrue);
    },
  );

  test('toggle saves and emits the enabled count', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.view!.enabledCount, 3);
    final changed = expectLater(
      eventBus.on<BookingRemindersChanged>(),
      emits(
        isA<BookingRemindersChanged>().having(
          (e) => e.enabledCount,
          'count',
          2,
        ),
      ),
    );
    await cubit.toggle('u1', 'twoHours', false);
    await changed;
    expect(cubit.state.view!.isEnabled('twoHours'), isFalse);
  });

  testWidgets('b9 shows the cards and the upcoming list', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    cubit.setUpcoming(const [
      UpcomingReminder(
        title: 'حلاقة + ذقن — كريم عادل',
        whenLabel: 'الجمعة ٢٧ نوفمبر — ٦:٠٠ م',
      ),
    ]);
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
    await tester.pump();
    expect(find.text('تذكيرات المواعيد'), findsOneWidget);
    expect(find.text('تذكير قبل الموعد بيوم'), findsOneWidget);
    expect(find.text('تنبيه وقت التحرك'), findsOneWidget);
    expect(find.text('حجوزاتك الجاية'), findsOneWidget);
    expect(find.text('٣ تذكيرات'), findsOneWidget);
  });

  testWidgets('travel alert off hides its card', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingRemindersScreen(
            config: BookingRemindersConfig(travelAlertEnabled: false),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('تنبيه وقت التحرك'), findsNothing);
  });
}
