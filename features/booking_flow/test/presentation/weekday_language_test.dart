/// The booking strip's weekday names follow the app's language.
///
/// The server names each day in Arabic («جمعة»); an English app read that word
/// inside an English screen, and the closed-day line read «جمعة 27: the venue
/// is closed…».
library;

import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_flow/src/presentation/widgets/flow_format.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  test('a weekday word follows the app language', () {
    AppMoney.reset();
    expect(flowWeekday('جمعة'), 'جمعة');

    AppMoney.apply(languageCode: 'en');
    expect(flowWeekday('جمعة'), 'Fri');
    expect(flowWeekday('خميس'), 'Thu');
    expect(flowWeekday('اثنين'), 'Mon');
    // An unknown word is left as it came.
    expect(flowWeekday('يوم'), 'يوم');
  });

  testWidgets('the strip names the days in English', (tester) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(
      () => cubit.startFlow(
        serviceId: 'bsvc-haircut',
        packageName: 'حلاقة + ذقن',
        specialistName: 'كريم عادل',
        venueName: 'صالون إليجانس',
        durationMin: 45,
        priceEgp: 120,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSlotsScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fri'), findsOneWidget);
    expect(find.text('Thu'), findsOneWidget);
    expect(find.text('جمعة'), findsNothing);
    expect(find.text('خميس'), findsNothing);
  });
}
