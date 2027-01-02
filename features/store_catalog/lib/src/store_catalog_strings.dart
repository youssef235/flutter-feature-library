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
    required this.addedToCart,
    required this.addToCartFailed,
    required this.inFavoritesTpl,
    required this.savePercentTpl,
    required this.sizePicker,
    required this.color,
    required this.colorOptionTpl,
    required this.description,
    required this.back,
    required this.productDetails,
    required this.fewer,
    required this.more,
    required this.addToCartTotalTpl,
    required this.addToCartTotalPlainTpl,
    required this.shippingTitle,
    required this.shippingDelivery,
    required this.cashOnDelivery,
    required this.freeReturns,
    required this.warranty,
    required this.specsTitle,
    required this.brandTpl,
    required this.sizesAvailableTpl,
    required this.colorsAvailableTpl,
    required this.soldTimesTpl,
    required this.similarProducts,
    required this.ratingCountTpl,
    required this.soldPlusTpl,
    required this.reviews,
    required this.discountTpl,
    required this.sizeTpl,
    required this.noMatchingReviews,
    required this.writeReview,
    required this.reviewCountTpl,
    required this.reviewSizeTpl,
    required this.storeReply,
    required this.helpfulTpl,
    required this.thanksPublished,
    required this.starTpl,
    required this.reviewHint,
    required this.mustBuyFirst,
    required this.reviewFailed,
    required this.publishing,
    required this.publishReview,
    required this.searchTitle,
    required this.searchFieldHint,
    required this.trending,
    required this.searchResults,
    required this.resultCountTpl,
    required this.noResults,
    required this.tryShorter,
    required this.orBrowse,
    required this.openProductTpl,
    required this.signInToFavorite,
    required this.signIn,
    required this.newBadge,
    required this.discountMinusTpl,
    required this.sortBestSelling,
    required this.sortPriceDesc,
    required this.sortNewest,
    required this.sortTopRated,
    required this.sortWithPhotos,
    required this.notFound,
    required this.mustBuyProduct,
    required this.pickRating,
    required this.loadFailed,
    required this.searchPlaceholder,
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

  // The product page.
  final String addedToCart;
  final String addToCartFailed;
  final String inFavoritesTpl;
  final String savePercentTpl;
  final String sizePicker;
  final String color;
  final String colorOptionTpl;
  final String description;
  final String back;
  final String productDetails;
  final String fewer;
  final String more;
  final String addToCartTotalTpl;
  final String addToCartTotalPlainTpl;
  final String shippingTitle;
  final String shippingDelivery;
  final String cashOnDelivery;
  final String freeReturns;
  final String warranty;
  final String specsTitle;
  final String brandTpl;
  final String sizesAvailableTpl;
  final String colorsAvailableTpl;
  final String soldTimesTpl;
  final String similarProducts;
  final String ratingCountTpl;
  final String soldPlusTpl;
  final String reviews;

  /// «خصم ٢٦٪» on a card's corner badge.
  final String discountTpl;

  // The reviews and search screens.
  final String sizeTpl;
  final String noMatchingReviews;
  final String writeReview;
  final String reviewCountTpl;
  final String reviewSizeTpl;
  final String storeReply;
  final String helpfulTpl;
  final String thanksPublished;
  final String starTpl;
  final String reviewHint;
  final String mustBuyFirst;
  final String reviewFailed;
  final String publishing;
  final String publishReview;
  final String searchTitle;
  final String searchFieldHint;
  final String trending;
  final String searchResults;
  final String resultCountTpl;
  final String noResults;
  final String tryShorter;
  final String orBrowse;
  final String openProductTpl;
  final String signInToFavorite;
  final String signIn;
  final String newBadge;
  final String discountMinusTpl;
  final String sortBestSelling;
  final String sortPriceDesc;
  final String sortNewest;
  final String sortTopRated;
  final String sortWithPhotos;
  final String notFound;
  final String mustBuyProduct;
  final String pickRating;
  final String loadFailed;

  /// The words inside the home's search bar. Its own string: the bar says
  /// «دور على قطعة أو ماركة», while the button's spoken name says «ابحث في
  /// المتجر» — two different sentences that must not be swapped.
  final String searchPlaceholder;

  /// The strings for the app's own language.
  static StoreCatalogStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String productCount(String n) => '$n $productCountSuffix';
  String discountsUpTo(String n) => '$discountsUpToPrefix $n$discountSuffix';
  String discountPercent(String n) => '$n$discountSuffix';
  String discount(String n) => discountTpl.replaceAll('{n}', n);
  /// The size is the catalogue's own text, so its digits follow the app:
  /// an English screen reads «Size 42», not «Size ٤٢».
  String size(String v) => sizeTpl.replaceAll('{s}', AppMoney.serverText(v));
  String reviewCount(String n) =>
      AppMoney.oneCount(reviewCountTpl.replaceAll('{n}', n));
  String reviewSize(String v, String ago) =>
      reviewSizeTpl
          .replaceAll('{s}', AppMoney.serverText(v))
          .replaceAll('{ago}', ago);
  String helpful(String n) => helpfulTpl.replaceAll('{n}', n);
  String stars(String n) => AppMoney.oneCount(starTpl.replaceAll('{n}', n));
  String resultCount(String n) =>
      AppMoney.oneCount(resultCountTpl.replaceAll('{n}', n));
  String openProduct(String name, String price) => openProductTpl
      .replaceAll('{name}', Bidi.isolateIfForeign(name))
      .replaceAll('{price}', price);
  String discountMinus(String n) => discountMinusTpl.replaceAll('{n}', n);
  String inFavorites(String name) =>
      inFavoritesTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String savePercent(String n) => savePercentTpl.replaceAll('{n}', n);
  String colorOption(String c) => colorOptionTpl.replaceAll('{c}', c);
  String addToCartTotal(String name, String total) => addToCartTotalTpl
      .replaceAll('{name}', Bidi.isolateIfForeign(name))
      .replaceAll('{total}', total);
  String addToCartTotalPlain(String total) =>
      addToCartTotalPlainTpl.replaceAll('{total}', total);
  String brand(String b) => brandTpl.replaceAll('{b}', b);
  String sizesAvailable(String n) => sizesAvailableTpl.replaceAll('{n}', n);
  String colorsAvailable(String n) => colorsAvailableTpl.replaceAll('{n}', n);
  String soldTimes(String n) =>
      AppMoney.oneCount(soldTimesTpl.replaceAll('{n}', n));
  String ratingCount(String n) =>
      AppMoney.oneCount(ratingCountTpl.replaceAll('{n}', n));
  String soldPlus(String n) => soldPlusTpl.replaceAll('{n}', n);
  String cartPieces(String n) => '$n $cartPiecesSuffix';
  String pickSizeAndColorFor(String name) =>
      pickSizeAndColorForTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String addToCartFor(String name) =>
      addToCartForTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String addToFavoritesFor(String name) =>
      addToFavoritesForTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String removeFromFavoritesFor(String name) => removeFromFavoritesForTpl
      .replaceAll('{name}', Bidi.isolateIfForeign(name));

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
    seeProduct: 'عرض المنتج',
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
    emptyTitle: 'لا توجد منتجات بعد',
    emptyMessage: 'المتجر يجهّز أول منتجاته.',
    emptyHint: 'عُد قريبًا، أو تصفّح الأقسام أعلاه.',
    emptyOwnerTitle: 'لا توجد منتجات في المتجر بعد',
    emptyOwnerHint: 'أضف أول منتج من لوحة التحكم، وسيظهر هنا للعملاء فورًا.',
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
    addedToCart: 'اتضاف للسلة',
    addToCartFailed: 'تعذّرت الإضافة إلى السلة، جرّب مجددًا',
    inFavoritesTpl: '{name} في المفضلة',
    savePercentTpl: 'وفّر {n}٪',
    sizePicker: 'المقاس EU — اختر مقاسك',
    color: 'اللون',
    colorOptionTpl: 'اللون {c}',
    description: 'الوصف',
    back: 'رجوع',
    productDetails: 'تفاصيل المنتج',
    fewer: 'قلّل الكمية',
    more: 'زوّد الكمية',
    addToCartTotalTpl: 'أضف {name} للسلة — {total}',
    addToCartTotalPlainTpl: 'أضف للسلة — {total}',
    shippingTitle: 'الشحن والاسترجاع',
    shippingDelivery: 'توصيل من ٢ لـ ٤ أيام عمل لكل المحافظات',
    cashOnDelivery: 'الدفع عند الاستلام متاح',
    freeReturns: 'إرجاع مجاني خلال ١٤ يوم',
    warranty: 'ضمان سنة على عيوب الصناعة',
    specsTitle: 'المواصفات',
    brandTpl: 'العلامة: {b}',
    sizesAvailableTpl: 'المقاسات المتاحة: {n}',
    colorsAvailableTpl: 'الألوان المتاحة: {n}',
    soldTimesTpl: 'اتباع: {n} مرة',
    similarProducts: 'منتجات مشابهة',
    ratingCountTpl: '({n} تقييم)',
    soldPlusTpl: 'بيع {n}+ مرة',
    reviews: 'التقييمات',
    discountTpl: 'خصم {n}٪',
    sizeTpl: 'مقاس {s}',
    noMatchingReviews: 'لا توجد تقييمات مطابقة',
    writeReview: 'اكتب تقييمك',
    reviewCountTpl: '{n} تقييم',
    reviewSizeTpl: 'مقاس {s} — {ago}',
    storeReply: 'رد المتجر',
    helpfulTpl: '{n} مفيد',
    thanksPublished: 'شكرًا، تقييمك اتنشر',
    starTpl: '{n} نجوم',
    reviewHint: 'قولنا رأيك في المنتج',
    mustBuyFirst: 'يجب شراء المنتج أولًا لكتابة تقييم.',
    reviewFailed: 'تعذّر نشر التقييم، جرّب مجددًا',
    publishing: 'بننشر…',
    publishReview: 'انشر التقييم',
    searchTitle: 'البحث',
    searchFieldHint: 'دوّر على منتج…',
    trending: 'الأكثر رواجًا الآن',
    searchResults: 'نتائج البحث',
    resultCountTpl: '{n} نتيجة',
    noResults: 'لا توجد نتائج مطابقة',
    tryShorter: 'جرّب كلمة أقصر أو اسم ماركة.',
    orBrowse: 'أو تصفّح الأقسام والأكثر رواجًا الآن أعلاه.',
    openProductTpl: 'افتح {name}، {price}',
    signInToFavorite: 'سجّل دخولك أولًا لإضافة المنتج إلى المفضلة',
    signIn: 'تسجيل الدخول',
    newBadge: 'جديد',
    discountMinusTpl: '-{n}٪',
    sortBestSelling: 'الأكثر مبيعًا',
    sortPriceDesc: 'السعر ↓',
    sortNewest: 'الأحدث',
    sortTopRated: 'الأعلى تقييم',
    sortWithPhotos: 'بالصور',
    notFound: 'هذا غير موجود',
    mustBuyProduct: 'لازم تشتري المنتج الأول',
    pickRating: 'اختار تقييم من ١ لـ ٥ نجوم',
    loadFailed: 'تعذّر التحميل، جرّب مرة أخرى',
    searchPlaceholder: 'دور على قطعة أو ماركة',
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
    addedToCart: 'Added to cart',
    addToCartFailed: 'Could not add to cart, try again',
    inFavoritesTpl: '{name} is in favourites',
    savePercentTpl: 'Save {n}%',
    sizePicker: 'Size EU — pick your size',
    color: 'Colour',
    colorOptionTpl: 'Colour {c}',
    description: 'Description',
    back: 'Back',
    productDetails: 'Product details',
    fewer: 'Fewer',
    more: 'More',
    addToCartTotalTpl: 'Add {name} to cart — {total}',
    addToCartTotalPlainTpl: 'Add to cart — {total}',
    shippingTitle: 'Shipping and returns',
    shippingDelivery: 'Delivery in 2-4 working days to every governorate',
    cashOnDelivery: 'Cash on delivery available',
    freeReturns: 'Free returns within 14 days',
    warranty: 'A year of warranty on manufacturing defects',
    specsTitle: 'Specifications',
    brandTpl: 'Brand: {b}',
    sizesAvailableTpl: 'Sizes available: {n}',
    colorsAvailableTpl: 'Colours available: {n}',
    soldTimesTpl: 'Sold {n} times',
    similarProducts: 'Similar products',
    ratingCountTpl: '({n} reviews)',
    soldPlusTpl: 'Sold {n}+ times',
    reviews: 'Reviews',
    discountTpl: 'Save {n}%',
    sizeTpl: 'Size {s}',
    noMatchingReviews: 'No matching reviews',
    writeReview: 'Write your review',
    reviewCountTpl: '{n} reviews',
    reviewSizeTpl: 'Size {s} — {ago}',
    storeReply: 'The store replied',
    helpfulTpl: '{n} found it helpful',
    thanksPublished: 'Thank you, your review is published',
    starTpl: '{n} stars',
    reviewHint: 'Tell us what you think of the product',
    mustBuyFirst: 'You have to buy the product before reviewing it.',
    reviewFailed: 'We could not publish the review; try again',
    publishing: 'Publishing…',
    publishReview: 'Publish the review',
    searchTitle: 'Search',
    searchFieldHint: 'Search for a product…',
    trending: 'Trending now',
    searchResults: 'Search results',
    resultCountTpl: '{n} results',
    noResults: 'No matching results',
    tryShorter: 'Try a shorter word or a brand name.',
    orBrowse: 'Or browse the categories and what is trending above.',
    openProductTpl: 'Open {name}, {price}',
    signInToFavorite: 'Sign in first to add to favourites',
    signIn: 'Sign in',
    newBadge: 'New',
    discountMinusTpl: '-{n}%',
    sortBestSelling: 'Best selling',
    sortPriceDesc: 'Price ↓',
    sortNewest: 'Newest',
    sortTopRated: 'Top rated',
    sortWithPhotos: 'With photos',
    notFound: 'That does not exist',
    mustBuyProduct: 'You have to buy the product first',
    pickRating: 'Pick a rating from 1 to 5 stars',
    loadFailed: 'Loading failed, try again',
    searchPlaceholder: 'Look for a piece or a brand',
  );
}
