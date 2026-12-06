import '../../domain/entities/menu.dart';
import '../../domain/repositories/catalog_repository.dart';

/// Offline catalog seeded with the exact Arabic sample menu from the
/// designs (restaurant/r2-menu, r3-dish): the same content the backend's
/// the backend seeder serves. Zero-latency fakes keep the composition
/// harness deterministic.
final class FakeCatalogRepository implements CatalogRepository {
  const FakeCatalogRepository();

  /// The sample restaurant id, shared with the backend seeder.
  static const String sampleRestaurantId = 'rest-sharq';

  static const menu = RestaurantMenu(
    restaurant: Restaurant(
      id: sampleRestaurantId,
      name: 'مطعم الشرق',
      cuisines: 'برجر وشاورما',
      rating: 4.7,
      ratingCount: 2300,
      deliveryTime: 'من ٢٥ لـ ٣٥ دقيقة',
      deliveryFee: 15,
    ),
    categories: [
      MenuCategory(id: 'cat-burger', name: 'برجر'),
      MenuCategory(id: 'cat-shawarma', name: 'شاورما'),
      MenuCategory(id: 'cat-meals', name: 'وجبات'),
      MenuCategory(id: 'cat-snacks', name: 'سناكس'),
      MenuCategory(id: 'cat-drinks', name: 'مشروبات'),
      MenuCategory(id: 'cat-desserts', name: 'حلويات'),
    ],
    items: [
      MenuItem(
        id: 'item-classic-burger',
        imageUrl: 'asset:assets/placeholders/menu-classic-burger.png',
        categoryId: 'cat-burger',
        name: 'برجر كلاسيك',
        description:
            'لحم بقري طازج ١٥٠ جرام، جبنة شيدر ذايبة، خس، طماطم، بصل مكرمل، وصوص الشرق الخاص في عيش بريوش محمص.',
        price: 85,
        badge: 'الأكثر مبيعًا',
        rating: 4.8,
        ratingCount: 860,
        calories: 540,
        sizes: [
          SizeOption(id: 'size-s', label: 'صغير', price: 85),
          SizeOption(id: 'size-m', label: 'وسط', price: 95),
          SizeOption(id: 'size-l', label: 'كبير', price: 110),
        ],
        extras: [
          ExtraOption(id: 'extra-cheese', label: 'جبنة شيدر زيادة', price: 12),
          ExtraOption(id: 'extra-bacon', label: 'بيف بيكون', price: 18),
          ExtraOption(id: 'extra-mushroom', label: 'صوص مشروم', price: 15),
          ExtraOption(id: 'extra-jalapeno', label: 'هالبينو', price: 8),
        ],
      ),
      MenuItem(
        id: 'item-double-cheese',
        imageUrl: 'asset:assets/placeholders/menu-double-cheese.png',
        categoryId: 'cat-burger',
        name: 'دبل تشيز برجر',
        description: 'قطعتا لحم، جبنة مضاعفة، بصل مكرمل',
        price: 125,
      ),
      MenuItem(
        id: 'item-shawarma-arabi',
        imageUrl: 'asset:assets/placeholders/menu-shawarma.png',
        categoryId: 'cat-shawarma',
        name: 'شاورما عربي',
        description: 'لحم مشوي على السيخ، ثومية، مخلل',
        price: 65,
      ),
      MenuItem(
        id: 'item-cheese-fries',
        imageUrl: 'asset:assets/placeholders/menu-cheese-fries.png',
        categoryId: 'cat-snacks',
        name: 'بطاطس تشيز صوص',
        description: 'بطاطس مقرمشة بصوص الجبنة والهالبينو',
        price: 35,
      ),
      MenuItem(
        id: 'item-lotus-shake',
        imageUrl: 'asset:assets/placeholders/menu-lotus-shake.png',
        categoryId: 'cat-drinks',
        name: 'ميلك شيك لوتس',
        description: 'آيس كريم فانيليا، بسكويت لوتس، كريمة',
        price: 55,
      ),
    ],
  );

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) {
    if (restaurantId.isNotEmpty && restaurantId != sampleRestaurantId) {
      throw const CatalogException(
        'restaurant_not_found',
        'المطعم ده مش موجود.',
      );
    }
    return Future.value(menu);
  }
}
