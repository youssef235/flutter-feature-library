import '../../domain/entities/store_favorite.dart';
import '../../domain/repositories/store_favorites_repository.dart';

/// Offline store favorites seeded with the design so1's six products.
final class FakeStoreFavoritesRepository implements StoreFavoritesRepository {
  final List<StoreFavoriteProduct> _favorites = [
    StoreFavoriteProduct(
      productId: 'sp-air-runner',
      name: 'سنيكرز إير رانر',
      brand: 'نايك سبورت',
      price: 1499,
    ),
    StoreFavoriteProduct(
      productId: 'sp-cross-mini',
      name: 'شنطة كروس ميني',
      brand: 'لوكس لاين',
      price: 899,
    ),
    StoreFavoriteProduct(
      productId: 'sp-pulse-pro',
      name: 'سماعة بلس برو',
      brand: 'ساوند ويف',
      price: 1250,
    ),
    StoreFavoriteProduct(
      productId: 'sp-trail-pro',
      name: 'سنيكرز تريل برو',
      brand: 'أديداس ترايل',
      price: 2999,
    ),
    StoreFavoriteProduct(
      productId: 'sp-urban-backpack',
      name: 'شنطة ظهر أوربن',
      brand: 'سيتي جير',
      price: 1650,
    ),
    StoreFavoriteProduct(
      productId: 'sp-ultra-bass',
      name: 'سماعة ألترا باس',
      brand: 'ساوند ويف',
      price: 950,
    ),
  ];

  @override
  Future<List<StoreFavoriteProduct>> favorites(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_favorites);
  }

  @override
  Future<void> add(
    String userId, {
    required String productId,
    required String name,
    required double price,
    required double rating,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (_favorites.any((f) => f.productId == productId)) return;
    _favorites.add(
      StoreFavoriteProduct(
        productId: productId,
        name: name,
        brand: '',
        price: price,
      ),
    );
  }

  @override
  Future<void> remove(String userId, String productId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _favorites.removeWhere((f) => f.productId == productId);
  }
}
