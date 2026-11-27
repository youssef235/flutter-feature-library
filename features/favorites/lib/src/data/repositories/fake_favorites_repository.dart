import '../../domain/entities/favorite_item.dart';
import '../../domain/repositories/favorites_repository.dart';

/// In-memory favorites for offline runs and tests, seeded with the exact
/// six dishes of design r14. Zero-latency fakes keep the composition
/// harness deterministic.
final class FakeFavoritesRepository implements FavoritesRepository {
  FakeFavoritesRepository();

  /// The r14 seed: برجر كلاسيك ٨٥ ★٤.٨ ... عصير مانجو طازج ٣٠ ★٤.٥.
  static const List<FavoriteItem> designSeed = [
    FavoriteItem(
      itemId: 'fav-burger',
      itemName: 'برجر كلاسيك',
      price: 85,
      rating: 4.8,
    ),
    FavoriteItem(
      itemId: 'fav-shawarma',
      itemName: 'شاورما عربي',
      price: 65,
      rating: 4.9,
    ),
    FavoriteItem(
      itemId: 'fav-double',
      itemName: 'دبل تشيز برجر',
      price: 125,
      rating: 4.6,
    ),
    FavoriteItem(
      itemId: 'fav-milkshake',
      itemName: 'ميلك شيك لوتس',
      price: 55,
      rating: 4.7,
    ),
    FavoriteItem(
      itemId: 'fav-family',
      itemName: 'وجبة شاورما عائلي',
      price: 220,
      rating: 4.8,
    ),
    FavoriteItem(
      itemId: 'fav-mango',
      itemName: 'عصير مانجو طازج',
      price: 30,
      rating: 4.5,
    ),
  ];

  final Map<String, List<FavoriteItem>> _favorites = {};

  List<FavoriteItem> _of(String userId) =>
      _favorites.putIfAbsent(userId, () => List.of(designSeed));

  @override
  Future<List<FavoriteItem>> favoritesOf(String userId) =>
      Future.value(List.unmodifiable(_of(userId)));

  @override
  Future<List<FavoriteItem>> add(String userId, FavoriteItem item) {
    final list = _of(userId);
    list.removeWhere((f) => f.itemId == item.itemId);
    list.add(item);
    return Future.value(List.unmodifiable(list));
  }

  @override
  Future<List<FavoriteItem>> remove(String userId, String itemId) {
    _of(userId).removeWhere((f) => f.itemId == itemId);
    return Future.value(List.unmodifiable(_of(userId)));
  }
}
