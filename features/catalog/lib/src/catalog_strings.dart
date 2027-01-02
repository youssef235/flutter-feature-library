import 'package:app_core/app_core.dart';

/// The words the menu and the dish screen draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class CatalogStrings {
  const CatalogStrings({
    this.isArabic = true,
    required this.loadFailed,
    required this.error,
    required this.pickDish,
    required this.dishTitle,
    required this.all,
    required this.searchResults,
    required this.discounts,
    required this.newlyAdded,
    required this.mostOrdered,
    required this.allSections,
    required this.sections,
    required this.searchHint,
    required this.ratingLabel,
    required this.deliveryLabel,
    required this.feeLabel,
    required this.sectionsLabel,
    required this.sortFeatured,
    required this.sortCheapest,
    required this.sortDearest,
    required this.noSuchItem,
    required this.tryOtherWord,
    required this.emptySection,
    required this.tryOtherSection,
    required this.sizeSection,
    required this.requiredTag,
    required this.extrasSection,
    required this.optionalTag,
    required this.moreQuantity,
    required this.lessQuantity,
    required this.orderNowTpl,
    required this.deliveryCodTpl,
    required this.deliveryTpl,
    required this.reviewsTpl,
    required this.caloriesTpl,
    required this.discountTpl,
    required this.openTpl,
    required this.removeFavTpl,
    required this.addFavTpl,
    required this.addToCartTpl,
    required this.addSelectionTpl,
    required this.addToCartPriceTpl,
    required this.restaurantNotFound,
  });

  /// A failure the screen words itself.
  final String restaurantNotFound;

  final String loadFailed;
  final String error;
  final String pickDish;
  final String dishTitle;
  final String all;
  final String searchResults;
  final String discounts;
  final String newlyAdded;
  final String mostOrdered;
  final String allSections;
  final String sections;
  final String searchHint;
  final String ratingLabel;
  final String deliveryLabel;
  final String feeLabel;
  final String sectionsLabel;
  final String sortFeatured;
  final String sortCheapest;
  final String sortDearest;
  final String noSuchItem;
  final String tryOtherWord;
  final String emptySection;
  final String tryOtherSection;
  final String sizeSection;
  final String requiredTag;
  final String extrasSection;
  final String optionalTag;
  final String moreQuantity;
  final String lessQuantity;
  final String orderNowTpl;
  final String deliveryCodTpl;
  final String deliveryTpl;
  final String reviewsTpl;
  final String caloriesTpl;
  final String discountTpl;
  final String openTpl;
  final String removeFavTpl;
  final String addFavTpl;
  final String addToCartTpl;
  final String addSelectionTpl;
  final String addToCartPriceTpl;

  /// Whether these words are Arabic; the digits follow them.
  final bool isArabic;

  /// «٫» in Arabic, «.» in English.
  String get decimalSeparator => isArabic ? '٫' : '.';

  /// The strings for the app's own language.
  static CatalogStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String orderNow(String time) => orderNowTpl.replaceAll('{time}', time);

  String deliveryCod(String price) =>
      deliveryCodTpl.replaceAll('{price}', price);

  String delivery(String price) => deliveryTpl.replaceAll('{price}', price);

  String reviews(String n) =>
      AppMoney.oneCount(reviewsTpl.replaceAll('{n}', n));

  String calories(String n) =>
      AppMoney.oneCount(caloriesTpl.replaceAll('{n}', n));

  String discount(String n) => discountTpl.replaceAll('{n}', n);

  String open(String name) =>
      openTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String removeFavourite(String name) =>
      removeFavTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String addFavourite(String name) =>
      addFavTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String addToCart(String name) =>
      addToCartTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String addSelection(String name, String price) => addSelectionTpl
      .replaceAll('{name}', Bidi.isolateIfForeign(name))
      .replaceAll('{price}', price);

  String addToCartPrice(String price) =>
      addToCartPriceTpl.replaceAll('{price}', price);

  static const CatalogStrings ar = CatalogStrings(
    loadFailed: 'تعذّر تحميل القائمة، جرّب مرة أخرى',
    error: 'حصلت مشكلة',
    pickDish: 'اختار طبق من المنيو',
    dishTitle: 'تفاصيل الطبق',
    all: 'الكل',
    searchResults: 'نتائج البحث',
    discounts: 'خصومات',
    newlyAdded: 'أضيف حديثًا',
    mostOrdered: 'الأكثر طلبًا',
    allSections: 'كل الأصناف',
    sections: 'الأصناف',
    searchHint: 'دوّر على صنف',
    ratingLabel: 'التقييم',
    deliveryLabel: 'التوصيل',
    feeLabel: 'رسوم',
    sectionsLabel: 'أقسام',
    sortFeatured: 'الأكثر رواجًا',
    sortCheapest: 'الأرخص',
    sortDearest: 'الأغلى',
    noSuchItem: 'لا يوجد صنف بهذا الاسم.',
    tryOtherWord: 'جرّب كلمة تانية أو امسح البحث',
    emptySection: 'لا توجد أصناف في هذا القسم بعد.',
    tryOtherSection: 'جرّب قسمًا آخر',
    sizeSection: 'الحجم',
    requiredTag: 'إجباري',
    extrasSection: 'إضافات',
    optionalTag: 'اختياري',
    moreQuantity: 'زوّد الكمية',
    lessQuantity: 'قلّل الكمية',
    orderNowTpl: 'اطلب الآن ويصلك في {time}',
    deliveryCodTpl: 'توصيل {price} · دفع عند الاستلام',
    deliveryTpl: 'توصيل {price}',
    reviewsTpl: '({n} تقييم)',
    caloriesTpl: '{n} سعر حراري',
    discountTpl: 'خصم {n}٪',
    openTpl: 'افتح {name}',
    removeFavTpl: 'شيل {name} من المفضلة',
    addFavTpl: 'ضيف {name} للمفضلة',
    addToCartTpl: 'ضيف {name} للسلة',
    addSelectionTpl: 'ضيف {name} للسلة — {price}',
    addToCartPriceTpl: 'إضافة للسلة — {price}',
    restaurantNotFound: 'هذا المطعم غير موجود.',
  );

  static const CatalogStrings en = CatalogStrings(
    isArabic: false,
    loadFailed: 'The menu could not load. Try again.',
    error: 'Something went wrong',
    pickDish: 'Pick a dish from the menu',
    dishTitle: 'Dish details',
    all: 'All',
    searchResults: 'Search results',
    discounts: 'Discounts',
    newlyAdded: 'Newly added',
    mostOrdered: 'Most ordered',
    allSections: 'All sections',
    sections: 'Sections',
    searchHint: 'Look for a dish',
    ratingLabel: 'Rating',
    deliveryLabel: 'Delivery',
    feeLabel: 'Fee',
    sectionsLabel: 'Sections',
    sortFeatured: 'Most popular',
    sortCheapest: 'Cheapest',
    sortDearest: 'Priciest',
    noSuchItem: 'No dish has that name.',
    tryOtherWord: 'Try another word or clear the search',
    emptySection: 'No dishes in this section yet.',
    tryOtherSection: 'Try another section',
    sizeSection: 'Size',
    requiredTag: 'Required',
    extrasSection: 'Extras',
    optionalTag: 'Optional',
    moreQuantity: 'More',
    lessQuantity: 'Less',
    orderNowTpl: 'Order now, delivered in {time}',
    deliveryCodTpl: 'Delivery {price} · cash on delivery',
    deliveryTpl: 'Delivery {price}',
    reviewsTpl: '({n} reviews)',
    caloriesTpl: '{n} calories',
    discountTpl: '{n}% off',
    openTpl: 'Open {name}',
    removeFavTpl: 'Take {name} out of your favourites',
    addFavTpl: 'Add {name} to your favourites',
    addToCartTpl: 'Add {name} to the cart',
    addSelectionTpl: 'Add {name} to the cart — {price}',
    addToCartPriceTpl: 'Add to the cart — {price}',
    restaurantNotFound: 'That restaurant is not there.',
  );
}
