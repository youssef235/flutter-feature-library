import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the menu speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the brand facts, the shelf titles, the
    // sort chips, the search hint and the card names.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = CatalogCubit(
      repository: const FakeCatalogRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(
      () => cubit.load(FakeCatalogRepository.sampleRestaurantId),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: MenuScreen(onItemTap: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final english in [
      'Rating',
      'Delivery',
      'Fee',
      'Sections',
      'All sections',
      'Most popular',
      'Cheapest',
      'Priciest',
    ]) {
      expect(find.text(english), findsWidgets, reason: english);
    }
    expect(find.text('Look for a dish'), findsOneWidget);
    for (final arabic in [
      'التقييم',
      'التوصيل',
      'رسوم',
      'أقسام',
      'كل الأصناف',
      'الأكثر رواجًا',
      'الأرخص',
      'دوّر على صنف',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  test('the catalogue words follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = CatalogStrings.forAppLanguage;
    expect(en.delivery('15 EGP'), 'Delivery 15 EGP');
    expect(en.reviews('12'), '(12 reviews)');
    expect(en.calories('320'), '320 calories');
    expect(en.discount('20'), '20% off');
    expect(en.addToCart('Burger'), 'Add Burger to the cart');
    expect(en.open('Burger'), 'Open Burger');
    expect(en.decimalSeparator, '.');

    AppMoney.apply(languageCode: 'ar');
    final ar = CatalogStrings.forAppLanguage;
    expect(ar.delivery('١٥ ج.م'), 'توصيل ١٥ ج.م');
    expect(ar.reviews('١٢'), '(١٢ تقييم)');
    expect(ar.discount('٢٠'), 'خصم ٢٠٪');
    expect(ar.decimalSeparator, '٫');
  });
}
