import 'package:app_core/app_core.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingChatCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingChatCubit(
      repository: FakeBookingChatRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the enquiry chat speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this chat used to answer in
    // Arabic whatever that choice said: the bar, the day chip, the composer's
    // hint and the send button's name.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingChatScreen(
            config: BookingChatConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enquiry'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Write your enquiry...'), findsOneWidget);
    expect(find.bySemanticsLabel('Send'), findsOneWidget);
    for (final arabic in ['استفسار', 'النهاردة', 'اكتب استفسارك...']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
