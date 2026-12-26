import 'package:app_core/app_core.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingBranchesCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingBranchesCubit(
      repository: FakeBookingBranchesRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the branches map speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the open/closed words, the
    // distance line, the pin labels and both buttons.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(cubit.load);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingBranchesScreen(
            config: BookingBranchesConfig(),
            mapEnabled: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Branches on the map'), findsOneWidget);
    expect(find.text('Book this branch'), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);
    for (final arabic in [
      'الفروع على الخريطة',
      'احجز في هذا الفرع',
      'الاتجاهات',
      'مفتوح',
      'مقفول',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
    expect(find.textContaining('كم'), findsNothing);
    expect(find.textContaining('يقفل'), findsNothing);
  });

  test('the distance line follows the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(
      BookingBranchesStrings.forAppLanguage.distance('1.4'),
      '1.4 km away',
    );
    expect(
      BookingBranchesStrings.forAppLanguage.addressCloses('12 Tahrir', '11 PM'),
      '12 Tahrir — closes 11 PM',
    );
    AppMoney.apply(languageCode: 'ar');
    expect(
      BookingBranchesStrings.forAppLanguage.distance('1.4'),
      'يبعد ١٫٤ كم',
    );
    expect(BookingBranchesStrings.forAppLanguage.closes('١١ م'), 'يقفل ١١ م');
  });
}
