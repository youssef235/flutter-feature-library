import 'package:app_core/app_core.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_favorites/src/presentation/screens/favorites_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Favorites screen (r14)', () {
    testWidgets('renders the count, cards, prices, ratings and add buttons',
        (tester) async {
      final cubit = FavoritesCubit(
          repository: FakeFavoritesRepository(), eventBus: EventBus());
      await cubit.loadFor('u-1');

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(config: FavoritesConfig()),
        ),
      ));

      expect(find.text('المفضلة'), findsOneWidget);
      expect(find.text('6 أصناف'), findsOneWidget);
      expect(find.text('برجر كلاسيك'), findsOneWidget);
      expect(find.text('٨٥ ج'.contains('ج') ? '85 ج' : ''), findsOneWidget);
      expect(find.text('★ 4.8'), findsOneWidget);
      expect(find.text('أضف للسلة'), findsWidgets);
    });

    testWidgets('hidden ratings config removes the stars', (tester) async {
      final cubit = FavoritesCubit(
          repository: FakeFavoritesRepository(), eventBus: EventBus());
      await cubit.loadFor('u-1');

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(
              config: FavoritesConfig(ratingsVisible: false)),
        ),
      ));

      expect(find.text('★ 4.8'), findsNothing);
    });

    testWidgets('tapping أضف للسلة emits the cart event', (tester) async {
      final eventBus = EventBus();
      final cubit = FavoritesCubit(
          repository: FakeFavoritesRepository(), eventBus: eventBus);
      await cubit.loadFor('u-1');
      final events = <FavoriteAddToCartRequested>[];
      final sub = eventBus.on<FavoriteAddToCartRequested>().listen(events.add);

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const FavoritesScreen(config: FavoritesConfig()),
        ),
      ));

      await tester.tap(find.byKey(const Key('favorites.addToCart.fav-burger')));
      await tester.pump();

      expect(events.single.itemName, 'برجر كلاسيك');
      sub.cancel();
    });
  });
}
