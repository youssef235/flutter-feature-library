import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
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
  late StoreOrdersCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the orders screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the tabs, the empty state
    // and every order card.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreOrdersScreen(
            userId: 'u1',
            strings: StoreOrdersStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('My orders'), findsOneWidget);
    expectEnglishMoney(tester);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Awaiting payment'), findsOneWidget);
    for (final arabic in ['طلباتي', 'الكل', 'بانتظار الدفع']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
