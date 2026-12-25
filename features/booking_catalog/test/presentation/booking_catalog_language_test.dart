import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Money is ours to format, so an English screen must never print it in
/// Arabic-Indic digits. The screen has to show a price at all, or the check
/// proves nothing.
final _money = RegExp(r'ج\.م|ر\.س|د\.إ|EGP|SAR|AED|\$');

void expectEnglishMoney(WidgetTester tester) {
  final arabicDigit = RegExp(r'[\u0660-\u0669]');
  final money = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
      .where(_money.hasMatch)
      .toList();
  expect(money, isNotEmpty, reason: 'no price on the screen to check');
  final offenders = money.where(arabicDigit.hasMatch).toList();
  expect(offenders, isEmpty, reason: 'Arabic digits in a price: $offenders');
}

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
    expectEnglishMoney(tester);
    expect(find.text('What are you booking today?'), findsOneWidget);
    expect(find.text('Specialities'), findsOneWidget);
    for (final arabic in ['صباح الخير', 'التخصصات', 'حجوزاتي']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the service text keeps its words and takes the app digits', (
    tester,
  ) async {
    // The service description is the shop's own text; its number follows the
    // app language, so an English screen reads 10, not ١٠.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingServiceScreen(strings: BookingCatalogStrings.en),
        ),
      ),
    );
    await tester.runAsync(() => cubit.openService('bsvc-haircut'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('10 دقايق'), findsWidgets);
    expect(find.textContaining('١٠ دقايق'), findsNothing);
  });
}
