import 'package:app_core/app_core.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FavoritesCubit', () {
    late FavoritesCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      cubit = FavoritesCubit(
        repository: FakeFavoritesRepository(),
        eventBus: eventBus,
      );
      await cubit.loadFor('u-1');
    });

    test('loads the six r14 design dishes', () {
      expect(cubit.state.status, FavoritesStatus.ready);
      expect(cubit.state.items, hasLength(6));
      expect(cubit.state.items.first.itemName, 'برجر كلاسيك');
      expect(cubit.state.items.last.itemName, 'عصير مانجو طازج');
    });

    test('the incoming contract adds without duplicating', () async {
      await cubit.onDishFavorited(
        itemId: 'fav-new',
        itemName: 'بيتزا خضار',
        price: 95,
        rating: 4.4,
      );
      expect(cubit.state.items, hasLength(7));

      await cubit.onDishFavorited(
        itemId: 'fav-new',
        itemName: 'بيتزا خضار',
        price: 99,
        rating: 4.4,
      );
      expect(cubit.state.items, hasLength(7));
      expect(cubit.state.items.last.price, 99);
    });

    test('remove drops one dish', () async {
      await cubit.remove('fav-burger');
      expect(cubit.state.items, hasLength(5));
      expect(cubit.state.items.any((f) => f.itemId == 'fav-burger'), isFalse);
    });

    test('addToCart emits for the host, never touching the cart', () async {
      final events = <FavoriteAddToCartRequested>[];
      final sub = eventBus.on<FavoriteAddToCartRequested>().listen(events.add);

      cubit.addToCart(cubit.state.items.first);
      await Future<void>.delayed(Duration.zero);

      expect(events.single.itemId, 'fav-burger');
      expect(events.single.unitPrice, 85);
      sub.cancel();
    });
  });
}
