import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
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
  late StoreCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Future<void> pumpProduct(
    WidgetTester tester, {
    StoreCatalogStrings? strings,
  }) async {
    tester.view.physicalSize = const Size(1400, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreProductScreen(strings: strings),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the product page speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; the product page used to
    // answer in Arabic whatever that choice said: the top bar, the size and
    // colour headings, the description, the specs, the reviews line and the
    // buy bar's button.
    addTearDown(AppMoney.reset);

    await pumpProduct(tester);
    expect(find.text('الوصف'), findsOneWidget);
    expect(find.text('الشحن والاسترجاع'), findsOneWidget);

    AppMoney.apply(languageCode: 'en');
    await pumpProduct(tester, strings: StoreCatalogStrings.en);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Shipping and returns'), findsOneWidget);
    expect(find.text('Specifications'), findsOneWidget);
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('Colour'), findsOneWidget);
    expectEnglishMoney(tester);

    for (final arabic in [
      'الوصف',
      'الشحن والاسترجاع',
      'المواصفات',
      'تفاصيل المنتج',
      'اللون',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the description keeps its words and takes the app digits', (
    tester,
  ) async {
    // The description is the shop's own text. Its words stay Arabic in an
    // English app; its numbers are numbers, so 36 reads 36, not ٣٦.
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    await pumpProduct(tester, strings: StoreCatalogStrings.en);

    expect(find.textContaining('260'), findsWidgets);
    expect(find.textContaining('٢٦٠'), findsNothing);
    expect(find.textContaining('14'), findsWidgets);
  });
}
