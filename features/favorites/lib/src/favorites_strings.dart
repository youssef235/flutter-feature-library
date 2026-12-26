import 'package:app_core/app_core.dart';

/// The words the favourites screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class FavoritesStrings {
  const FavoritesStrings({
    this.isArabic = true,
    required this.title,
    required this.empty,
    required this.countTpl,
    required this.itemOne,
    required this.itemMany,
    required this.removeTpl,
    required this.addToCartTpl,
    required this.addToCart,
  });

  final String title;
  final String empty;
  final String countTpl;
  final String itemOne;
  final String itemMany;
  final String removeTpl;
  final String addToCartTpl;
  final String addToCart;

  /// Whether these words are Arabic; the digits follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static FavoritesStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// «٣ أصناف» / «3 items».
  String count(num n) => countTpl
      .replaceAll('{n}', AppMoney.digits('$n'))
      .replaceAll('{unit}', n == 1 ? itemOne : itemMany);

  String remove(String name) =>
      removeTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String addToCartNamed(String name) =>
      addToCartTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  static const FavoritesStrings ar = FavoritesStrings(
    title: 'المفضلة',
    empty: 'لا توجد أصناف في المفضلة بعد',
    countTpl: '{n} أصناف',
    itemOne: 'صنف',
    itemMany: 'أصناف',
    removeTpl: 'شيل {name} من المفضلة',
    addToCartTpl: 'ضيف {name} للسلة',
    addToCart: 'أضف للسلة',
  );

  static const FavoritesStrings en = FavoritesStrings(
    isArabic: false,
    title: 'Favourites',
    empty: 'Nothing in your favourites yet',
    countTpl: '{n} {unit}',
    itemOne: 'item',
    itemMany: 'items',
    removeTpl: 'Take {name} out of your favourites',
    addToCartTpl: 'Add {name} to the cart',
    addToCart: 'Add to the cart',
  );
}
