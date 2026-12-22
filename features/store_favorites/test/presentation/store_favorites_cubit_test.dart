import 'package:app_core/app_core.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store whose favorites feature is switched off: the backend answers 403
/// FEATURE_NOT_ENABLED, which the repository maps to `feature_disabled`.
final class _FeatureOffRepository implements StoreFavoritesRepository {
  @override
  Future<List<StoreFavoriteProduct>> favorites(String userId) async => [];

  @override
  Future<void> add(
    String userId, {
    required String productId,
    required String name,
    required double price,
    required double rating,
  }) async => throw const StoreFavoritesException(
    'feature_disabled',
    'المفضلة مش مفعّلة في المتجر ده',
  );

  @override
  Future<void> remove(String userId, String productId) async {}
}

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

  test('a refused add keeps the reason, so the heart can stay quiet', () async {
    final off = StoreFavoritesCubit(
      repository: _FeatureOffRepository(),
      eventBus: eventBus,
    );
    final ok = await off.add(
      'u1',
      productId: 'sp-oversize-tee',
      name: 'تيشيرت أوفرسايز',
      price: 350,
      rating: 4.5,
    );
    expect(ok, isFalse);
    expect(off.state.lastFailureCode, 'feature_disabled');
  });
}
