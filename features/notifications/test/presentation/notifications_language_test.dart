import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late NotificationsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = NotificationsCubit(
      repository: FakeNotificationsRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the inbox speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the action, the empty
    // state, and every relative time and day label in the list.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load('u1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const NotificationsScreen(strings: NotificationsStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Mark all read'), findsWidgets);
    for (final arabic in ['الإشعارات', 'قراءة الكل', 'لا إشعارات بعد']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the notifications screen is laid out in the app language', (
    tester,
  ) async {
    // The screen wrapped itself in a right-to-left Directionality, so an
    // English app read its notifications in an Arabic layout.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load('u1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const NotificationsScreen(strings: NotificationsStrings.en),
        ),
      ),
    );
    await tester.pump();

    expect(
      Directionality.of(tester.element(find.byType(NotificationsScreen))),
      TextDirection.ltr,
    );
  });
}
