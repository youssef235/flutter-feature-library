import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_cart/src/presentation/widgets/store_cart_format.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Money and counts are ours to format, so they follow the app's language.
/// A product's size or colour is the server's text and stays as it came.
void expectEnglishNumbers(WidgetTester tester) {
  final arabicDigit = RegExp(r'[\u0660-\u0669]');
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
  final money = texts
      .where((t) => t.contains('ج.م') && arabicDigit.hasMatch(t))
      .toList();
  expect(money, isEmpty, reason: 'Arabic digits in a price: $money');
  final counts = texts
      .where(
        (t) =>
            (t.startsWith('Products (') || t.contains(' items ·')) &&
            arabicDigit.hasMatch(t),
      )
      .toList();
  expect(counts, isEmpty, reason: 'Arabic digits in a count: $counts');
}

void main() {
  late EventBus eventBus;
  late StoreCartCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Future<void> pumpCart(
    WidgetTester tester, {
    StoreCartStrings? strings,
  }) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreCartScreen(strings: strings),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the cart speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; the cart used to answer in
    // Arabic whatever that choice said: the title, the summary rows, the
    // coupon row and the checkout bar.
    addTearDown(AppMoney.reset);

    await pumpCart(tester);
    expect(find.text('سلة التسوق'), findsOneWidget);
    expect(find.text('إتمام الشراء'), findsWidgets);

    AppMoney.apply(languageCode: 'en');
    await pumpCart(tester, strings: StoreCartStrings.en);
    expect(find.text('Shopping cart'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Checkout'), findsWidgets);
    expect(find.text('Coupon code'), findsWidgets);
    expectEnglishNumbers(tester);

    for (final arabic in [
      'سلة التسوق',
      'المجموع الفرعي',
      'إتمام الشراء',
      'كود الخصم',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the checkout speaks the app language', (tester) async {
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCheckoutScreen(strings: StoreCartStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Shipping address'), findsOneWidget);
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Checkout'), findsWidgets);
    expectEnglishNumbers(tester);
    for (final arabic in ['عنوان الشحن', 'طريقة الدفع', 'إتمام الشراء']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  test('a product name keeps its words and takes the app digits', () {
    // The name is the shop's text. Its numbers are numbers, so an English
    // reader hears «تيشيرت 3 قطع», not «تيشيرت ٣ قطع».
    addTearDown(AppMoney.reset);
    const entry = StoreCartEntry(
      id: 'l1',
      productId: 'p1',
      name: 'تيشيرت ٣ قطع',
      sizeLabel: '٤٢',
      colorLabel: '',
      unitPrice: 100,
      quantity: 1,
    );

    AppMoney.reset();
    expect(cartSpokenName(entry), 'تيشيرت ٣ قطع مقاس ٤٢');

    AppMoney.apply(languageCode: 'en');
    expect(cartSpokenName(entry), 'تيشيرت 3 قطع Size 42');
  });

  testWidgets('the size on the line reads the app digits', (tester) async {
    // The visible line printed the server's «٤٢» under an English name.
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    await pumpCart(tester, strings: StoreCartStrings.en);
    expect(find.textContaining('٤٢'), findsNothing);
  });
}
