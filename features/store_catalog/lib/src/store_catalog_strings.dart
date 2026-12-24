import 'package:app_core/app_core.dart';

/// The words the store catalog draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and the catalog used to answer
/// in Arabic whatever that choice said. Every word the customer reads lives
/// here now: a screen asks [forAppLanguage] (or the strings it was mounted
/// with) instead of holding a literal.
///
/// The pattern is the one `features/settings` established: one class, `ar` and
/// `en`, and a getter that reads [AppMoney.language]. Batches move screens
/// over one at a time; a screen that still holds a literal is a screen this
/// file has not reached yet, not a decision.
final class StoreCatalogStrings {
  const StoreCatalogStrings({
    required this.error,
    required this.newest,
    required this.products,
    required this.allProducts,
    required this.filters,
    required this.categories,
    required this.shop,
    required this.curated,
    required this.seasonSale,
    required this.flashOffers,
    required this.discoverCollection,
    required this.store,
    required this.browseCategories,
    required this.seeProduct,
    required this.seeAll,
    required this.all,
    required this.sortFeatured,
    required this.sortCheapest,
    required this.sortDearest,
    required this.searchHint,
    required this.cart,
    required this.pickSizeAndColor,
    required this.addToCart,
    required this.addToFavorites,
    required this.removeFromFavorites,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyHint,
    required this.emptyOwnerTitle,
    required this.emptyOwnerHint,
    required this.emptyOwnerAction,
    required this.productCountSuffix,
    required this.discountsUpToPrefix,
    required this.discountSuffix,
    required this.cartPiecesSuffix,
    required this.pickSizeAndColorForTpl,
    required this.addToCartForTpl,
    required this.addToFavoritesForTpl,
    required this.removeFromFavoritesForTpl,
    required this.decimalSeparator,
    required this.discountTpl,
  });

  final String error;
  final String newest;
  final String products;
  final String allProducts;
  final String filters;
  final String categories;
  final String shop;
  final String curated;
  final String seasonSale;
  final String flashOffers;
  final String discoverCollection;
  final String store;
  final String browseCategories;
  final String seeProduct;
  final String seeAll;
  final String all;
  final String sortFeatured;
  final String sortCheapest;
  final String sortDearest;
  final String searchHint;
  final String cart;
  final String pickSizeAndColor;
  final String addToCart;
  final String addToFavorites;
  final String removeFromFavorites;
  final String emptyTitle;
  final String emptyMessage;
  final String emptyHint;
  final String emptyOwnerTitle;
  final String emptyOwnerHint;
  final String emptyOwnerAction;

  /// «منتج» after a number.
  final String productCountSuffix;

  /// «خصومات لحد» before a percentage.
  final String discountsUpToPrefix;

  /// «٪» after a discount number.
  final String discountSuffix;

  /// «قطعة» after the cart's count.
  final String cartPiecesSuffix;

  /// The same words as [pickSizeAndColor] and friends, with the product's name
  /// in them; `{name}` is where the name goes. Each language keeps its own
  /// phrasing, so the name lands where that language puts it.
  final String pickSizeAndColorForTpl;
  final String addToCartForTpl;
  final String addToFavoritesForTpl;
  final String removeFromFavoritesForTpl;

  /// What a rating's decimal point looks like: «٤٫٥» in Arabic, «4.5» in
  /// English. Digits already follow the language; the point did not.
  final String decimalSeparator;

  /// «خصم ٢٦٪» on a card's corner badge.
  final String discountTpl;

  /// The strings for the app's own language.
  static StoreCatalogStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String productCount(String n) => '$n $productCountSuffix';
  String discountsUpTo(String n) => '$discountsUpToPrefix $n$discountSuffix';
  String discountPercent(String n) => '$n$discountSuffix';
  String discount(String n) => discountTpl.replaceAll('{n}', n);
  String cartPieces(String n) => '$n $cartPiecesSuffix';
  String pickSizeAndColorFor(String name) =>
      pickSizeAndColorForTpl.replaceAll('{name}', name);
  String addToCartFor(String name) =>
      addToCartForTpl.replaceAll('{name}', name);
  String addToFavoritesFor(String name) =>
      addToFavoritesForTpl.replaceAll('{name}', name);
  String removeFromFavoritesFor(String name) =>
      removeFromFavoritesForTpl.replaceAll('{name}', name);

  static const StoreCatalogStrings ar = StoreCatalogStrings(
    error: 'حصل خطأ',
    newest: 'وصل حديثًا',
    products: 'المنتجات',
    allProducts: 'كل المنتجات',
    filters: 'فلاتر',
    categories: 'الأقسام',
    shop: 'تسوّق',
    curated: 'تشكيلة مختارة',
    seasonSale: 'تخفيضات نهاية الموسم',
    flashOffers: 'عروض الفلاش',
    discoverCollection: 'اكتشف المجموعة',
    store: 'المتجر',
    browseCategories: 'تصفّح الأقسام',
    seeProduct: 'شوف المنتج',
    seeAll: 'عرض الكل',
    all: 'الكل',
    sortFeatured: 'الأكثر طلباً',
    sortCheapest: 'الأقل سعراً',
    sortDearest: 'الأعلى سعراً',
    searchHint: 'ابحث في المتجر',
    cart: 'السلة',
    pickSizeAndColor: 'اختار المقاس واللون',
    addToCart: 'أضف للسلة',
    addToFavorites: 'ضيف للمفضلة',
    removeFromFavorites: 'شيل من المفضلة',
    emptyTitle: 'لسه مفيش منتجات',
    emptyMessage: 'المتجر لسه بيجهّز أول منتجاته.',
    emptyHint: 'ارجع تاني قريب، أو اتفرج على الأقسام فوق.',
    emptyOwnerTitle: 'المتجر لسه مفيش فيه منتجات',
    emptyOwnerHint: 'ضيف أول منتج من لوحة التحكم، وهيظهر هنا للعملاء على طول.',
    emptyOwnerAction: 'افتح صفحة المنتجات',
    productCountSuffix: 'منتج',
    discountsUpToPrefix: 'خصومات لحد',
    discountSuffix: '٪',
    cartPiecesSuffix: 'قطعة',
    pickSizeAndColorForTpl: 'اختار المقاس واللون لـ{name}',
    addToCartForTpl: 'ضيف {name} للسلة',
    addToFavoritesForTpl: 'ضيف {name} للمفضلة',
    removeFromFavoritesForTpl: 'شيل {name} من المفضلة',
    decimalSeparator: '٫',
    discountTpl: 'خصم {n}٪',
  );

  static const StoreCatalogStrings en = StoreCatalogStrings(
    error: 'Something went wrong',
    newest: 'New in',
    products: 'Products',
    allProducts: 'All products',
    filters: 'Filters',
    categories: 'Categories',
    shop: 'Shop',
    curated: 'Selected picks',
    seasonSale: 'End of season sale',
    flashOffers: 'Flash offers',
    discoverCollection: 'Discover the collection',
    store: 'Store',
    browseCategories: 'Browse the categories',
    seeProduct: 'See the product',
    seeAll: 'See all',
    all: 'All',
    sortFeatured: 'Most popular',
    sortCheapest: 'Lowest price',
    sortDearest: 'Highest price',
    searchHint: 'Search the store',
    cart: 'Cart',
    pickSizeAndColor: 'Pick the size and colour',
    addToCart: 'Add to cart',
    addToFavorites: 'Add to favourites',
    removeFromFavorites: 'Remove from favourites',
    emptyTitle: 'No products yet',
    emptyMessage: 'The store is still preparing its first products.',
    emptyHint: 'Come back soon, or browse the categories above.',
    emptyOwnerTitle: 'This store has no products yet',
    emptyOwnerHint:
        'Add the first product from the dashboard and it shows '
        'here for customers right away.',
    emptyOwnerAction: 'Open the products page',
    productCountSuffix: 'products',
    discountsUpToPrefix: 'Discounts up to',
    discountSuffix: '%',
    cartPiecesSuffix: 'items',
    pickSizeAndColorForTpl: 'Pick the size and colour for {name}',
    addToCartForTpl: 'Add {name} to cart',
    addToFavoritesForTpl: 'Add {name} to favourites',
    removeFromFavoritesForTpl: 'Remove {name} from favourites',
    decimalSeparator: '.',
    discountTpl: 'Save {n}%',
  );
}
