import 'package:app_core/app_core.dart';

/// The words the favourites screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class StoreFavoritesStrings {
  const StoreFavoritesStrings({
    required this.title,
    required this.error,
    required this.signInToSee,
    required this.empty,
    required this.one,
    required this.two,
    required this.countTpl,
    required this.openTpl,
    required this.removeTpl,
    required this.remove,
    required this.notFound,
    required this.disabled,
  });

  final String title;
  final String error;
  final String signInToSee;
  final String empty;

  /// «منتج واحد» — the count for one.
  final String one;

  /// «منتجين» — the count for two.
  final String two;
  final String countTpl;
  final String openTpl;
  final String removeTpl;
  final String remove;
  final String notFound;
  final String disabled;

  /// The strings for the app's own language.
  static StoreFavoritesStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// The count beside the title: Arabic says one, two and then a number;
  /// English says the number.
  String count(int n, String digits) {
    if (n == 1) return one;
    if (n == 2 && two.isNotEmpty) return two;
    return countTpl.replaceAll('{n}', digits);
  }

  String open(String name) =>
      openTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String removeNamed(String name) =>
      removeTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  static const StoreFavoritesStrings ar = StoreFavoritesStrings(
    title: 'المفضلة',
    error: 'حصل خطأ',
    signInToSee: 'سجّل دخولك لعرض مفضلتك',
    empty: 'لم تُضف أي شيء إلى المفضلة بعد',
    one: 'منتج واحد',
    two: 'منتجين',
    countTpl: '{n} منتجات',
    openTpl: 'افتح {name}',
    removeTpl: 'شيل {name} من المفضلة',
    remove: 'مسح',
    notFound: 'هذا المنتج غير موجود',
    disabled: 'المفضلة غير مفعّلة في هذا المتجر',
  );

  static const StoreFavoritesStrings en = StoreFavoritesStrings(
    title: 'Favourites',
    error: 'Something went wrong',
    signInToSee: 'Sign in to see your favourites',
    empty: 'You have not added anything to your favourites yet',
    one: '1 product',
    two: '',
    countTpl: '{n} products',
    openTpl: 'Open {name}',
    removeTpl: 'Remove {name} from favourites',
    remove: 'Remove',
    notFound: 'That product does not exist',
    disabled: 'Favourites are not enabled in this store',
  );
}
