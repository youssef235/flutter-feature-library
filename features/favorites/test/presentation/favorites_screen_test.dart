import 'package:app_core/app_core.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Favorites screen (r14)', () {
    testWidgets('renders the count, cards, prices, ratings and add buttons', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = FavoritesCubit(
        repository: FakeFavoritesRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const FavoritesScreen(config: FavoritesConfig()),
          ),
        ),
      );

      expect(find.text('المفضلة'), findsOneWidget);
      expect(find.text('٦ أصناف'), findsOneWidget);
      expect(find.text('برجر كلاسيك'), findsOneWidget);
      expect(find.text('٨٥ ج.م'), findsOneWidget);
      expect(find.text('★ ٤.٨'), findsWidgets);
      expect(find.text('أضف للسلة'), findsWidgets);
    });

    testWidgets('an English dish name still gets its own glyph', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = FavoritesCubit(
        repository: FakeFavoritesRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');

      Widget screen() => MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(config: FavoritesConfig()),
        ),
      );

      await tester.pumpWidget(screen());
      final before = tester.widgetList(find.byIcon(Icons.lunch_dining)).length;

      await cubit.onDishFavorited(
        itemId: 'fav-en',
        itemName: 'Classic Burger',
        price: 120,
        rating: 4.5,
      );
      await tester.pumpWidget(screen());
      await tester.pump();

      // One more dish glyph than the Arabic catalogue drew: before, an
      // English name fell back to the generic restaurant glyph.
      expect(
        tester.widgetList(find.byIcon(Icons.lunch_dining)).length,
        before + 1,
      );
    });

    testWidgets('a chocolate cake is not a drink', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = FavoritesCubit(
        repository: FakeFavoritesRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');

      Widget screen() => MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(config: FavoritesConfig()),
        ),
      );

      await tester.pumpWidget(screen());
      final drinks = tester.widgetList(find.byIcon(Icons.local_drink_outlined)).length;
      final generic = tester.widgetList(find.byIcon(Icons.restaurant)).length;

      await cubit.onDishFavorited(
        itemId: 'fav-choc',
        itemName: 'Chocolate Cake',
        price: 90,
        rating: 4.2,
      );
      await tester.pumpWidget(screen());
      await tester.pump();

      // «Chocolate» carries «cola» inside it: the drink glyph must not grow,
      // and the dish takes the generic one.
      expect(
        tester.widgetList(find.byIcon(Icons.local_drink_outlined)).length,
        drinks,
      );
      expect(tester.widgetList(find.byIcon(Icons.restaurant)).length, generic + 1);
    });

    testWidgets('hidden ratings config removes the stars', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = FavoritesCubit(
        repository: FakeFavoritesRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const FavoritesScreen(
              config: FavoritesConfig(ratingsVisible: false),
            ),
          ),
        ),
      );

      expect(find.text('★ ٤.٨'), findsNothing);
    });

    testWidgets('tapping أضف للسلة emits the cart event', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final eventBus = EventBus();
      final cubit = FavoritesCubit(
        repository: FakeFavoritesRepository(),
        eventBus: eventBus,
      );
      await cubit.loadFor('u-1');
      final events = <FavoriteAddToCartRequested>[];
      final sub = eventBus.on<FavoriteAddToCartRequested>().listen(events.add);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const FavoritesScreen(config: FavoritesConfig()),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('favorites.addToCart.fav-burger')));
      await tester.pump();

      expect(events.single.itemName, 'برجر كلاسيك');
      sub.cancel();
    });
  });
}
