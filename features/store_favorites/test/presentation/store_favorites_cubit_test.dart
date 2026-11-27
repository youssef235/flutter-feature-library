import 'package:app_core/app_core.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late StoreFavoritesCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreFavoritesCubit(
      repository: FakeStoreFavoritesRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the grid loads the six design products', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.status, StoreFavoritesStatus.ready);
    expect(cubit.state.favorites, hasLength(6));
    expect(cubit.state.count, 6);
    expect(cubit.state.favorites.first.name, 'سنيكرز إير رانر');
  });

  test('the heart tap removes the card', () async {
    await cubit.loadFor('u1');
    await cubit.remove('u1', 'sp-trail-pro');
    expect(cubit.state.favorites, hasLength(5));
    expect(
      cubit.state.favorites.any((f) => f.productId == 'sp-trail-pro'),
      isFalse,
    );
    expect(cubit.state.removingId, isNull);
  });

  test('a card tap emits StoreFavoriteProductOpened', () async {
    final opened = expectLater(
      eventBus.on<StoreFavoriteProductOpened>(),
      emits(isA<StoreFavoriteProductOpened>()),
    );
    cubit.openProduct('sp-air-runner');
    await opened;
  });

  test('add puts a catalog product into the grid and is idempotent', () async {
    await cubit.loadFor('u1');
    final ok = await cubit.add(
      'u1',
      productId: 'sp-oversize-tee',
      name: 'تيشيرت أوفرسايز',
      price: 350,
      rating: 4.5,
    );
    expect(ok, isTrue);
    expect(cubit.state.favorites, hasLength(7));
    await cubit.add(
      'u1',
      productId: 'sp-oversize-tee',
      name: 'تيشيرت أوفرسايز',
      price: 350,
      rating: 4.5,
    );
    expect(cubit.state.favorites, hasLength(7));
  });
}
