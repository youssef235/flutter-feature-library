/// The clinic home in an English app: the banner and the specialty chips are
/// the platform's own values, so the screen must read them in English. The
/// dictionary had the entries and the widgets skipped it; this pins the screen.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('the banner and the chips read English', (tester) async {
    AppMoney.apply(languageCode: 'en');
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
    await tester.runAsync(() => cubit.load());

    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingHomeScreen(
            config: BookingCatalogConfig(promoEnabled: true),
            strings: BookingCatalogStrings.en,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The banner: title, subtitle and the button.
    expect(find.text('25% off your first booking'), findsOneWidget);
    expect(find.text('For new customers — on every care and spa service'),
        findsOneWidget);
    expect(find.text('Book now'), findsOneWidget);
    // The specialty chips.
    // A chip, plus the same word on a venue whose tag is that specialty.
    expect(find.text('Barber'), findsWidgets);
    expect(find.text('Dentist'), findsWidgets);
    expect(find.text('Spa'), findsWidgets);
    expect(find.text('Training'), findsWidgets);
    // The banner and the chips carry no Arabic any more.
    expect(find.textContaining('خصم'), findsNothing);
    expect(find.textContaining('احجز الآن'), findsNothing);
    expect(find.text('حلاقة'), findsNothing);
  });
}
