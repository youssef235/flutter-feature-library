import 'package:app_core/app_core.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the favourites screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the count, the empty line, the
    // remove button's name and the add-to-cart button.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = FavoritesCubit(
      repository: FakeFavoritesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(config: FavoritesConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Favourites'), findsOneWidget);
    expect(find.textContaining('items'), findsWidgets);
    expect(find.text('Add to the cart'), findsWidgets);
    for (final arabic in ['المفضلة', 'أضف للسلة', 'أصناف']) {
      expect(find.textContaining(arabic), findsNothing, reason: arabic);
    }
    expect(find.textContaining('شيل '), findsNothing);
  });

  test('the count and the two button names follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = FavoritesStrings.forAppLanguage;
    expect(en.count(6), '6 items');
    expect(en.count(1), '1 item');
    expect(en.remove('Burger'), 'Take Burger out of your favourites');
    expect(en.addToCartNamed('Burger'), 'Add Burger to the cart');

    AppMoney.apply(languageCode: 'ar');
    final ar = FavoritesStrings.forAppLanguage;
    expect(ar.count(6), '٦ أصناف');
    expect(ar.remove('برجر'), 'شيل برجر من المفضلة');
  });
}
