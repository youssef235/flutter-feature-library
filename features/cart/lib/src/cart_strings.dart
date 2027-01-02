import 'package:app_core/app_core.dart';

/// The words the cart draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this cart used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class CartStrings {
  const CartStrings({
    this.isArabic = true,
    required this.title,
    required this.clear,
    required this.emptyTitle,
    required this.emptyBody,
    required this.emptyHint,
    required this.checkoutTpl,
    required this.addMore,
    required this.subtotal,
    required this.discountTpl,
    required this.delivery,
    required this.serviceFee,
    required this.total,
    required this.couponHint,
    required this.apply,
    required this.cartLabelEmpty,
    required this.cartLabelTpl,
    required this.viewCartTpl,
    required this.itemOne,
    required this.itemMany,
    required this.currencySuffix,
    required this.decreaseTpl,
    required this.increaseTpl,
    required this.couponUnknown,
  });

  /// A discount code the server does not know.
  final String couponUnknown;

  final String title;
  final String clear;
  final String emptyTitle;
  final String emptyBody;
  final String emptyHint;
  final String checkoutTpl;
  final String addMore;
  final String subtotal;
  final String discountTpl;
  final String delivery;
  final String serviceFee;
  final String total;
  final String couponHint;
  final String apply;
  final String cartLabelEmpty;
  final String cartLabelTpl;
  final String viewCartTpl;
  final String itemOne;
  final String itemMany;
  final String currencySuffix;
  final String decreaseTpl;
  final String increaseTpl;

  /// Whether these words are Arabic; the counters follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static CartStrings get forAppLanguage => AppMoney.language.isArabic ? ar : en;

  /// «إتمام الطلب — ١٢٣ ج.م» / «Checkout — 123 EGP».
  String checkout(String total) => checkoutTpl.replaceAll('{total}', total);

  String discount(String code) => discountTpl.replaceAll('{code}', code);

  /// The word for one item count: «صنف» / «أصناف», «item» / «items».
  String unit(int count) => count == 1 ? itemOne : itemMany;

  /// «السلة، ٣ أصناف» / «Cart, 3 items».
  String cartLabel(String count, int n) =>
      cartLabelTpl.replaceAll('{count}', count).replaceAll('{unit}', unit(n));

  /// «عرض السلة — ٣ أصناف» / «View the cart — 3 items».
  String viewCart(String count, int n) =>
      viewCartTpl.replaceAll('{count}', count).replaceAll('{unit}', unit(n));

  String decrease(String name) =>
      decreaseTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String increase(String name) =>
      increaseTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  static const CartStrings ar = CartStrings(
    title: 'السلة',
    clear: 'تفريغ',
    emptyTitle: 'سلتك فاضية',
    emptyBody: 'لم تُضف أي منتج بعد.',
    emptyHint: 'تصفّح المنتجات، وكل ما تضيفه ستجده هنا.',
    checkoutTpl: 'إتمام الطلب — {total}',
    addMore: 'إضافة المزيد من المنيو',
    subtotal: 'المجموع الفرعي',
    discountTpl: 'الخصم ({code})',
    delivery: 'التوصيل',
    serviceFee: 'رسوم الخدمة',
    total: 'الإجمالي',
    couponHint: 'هل لديك كود خصم؟',
    apply: 'تطبيق',
    cartLabelEmpty: 'السلة',
    cartLabelTpl: 'السلة، {count} {unit}',
    viewCartTpl: 'عرض السلة — {count} {unit}',
    itemOne: 'صنف',
    itemMany: 'أصناف',
    currencySuffix: 'ج',
    decreaseTpl: 'قلّل كمية {name}',
    increaseTpl: 'زوّد كمية {name}',
    couponUnknown: 'كود الخصم هذا غير صحيح.',
  );

  static const CartStrings en = CartStrings(
    isArabic: false,
    title: 'Cart',
    clear: 'Empty it',
    emptyTitle: 'Your cart is empty',
    emptyBody: 'You have not added anything yet.',
    emptyHint: 'Browse the products; anything you add will be here.',
    checkoutTpl: 'Checkout — {total}',
    addMore: 'Add more from the menu',
    subtotal: 'Subtotal',
    discountTpl: 'Discount ({code})',
    delivery: 'Delivery',
    serviceFee: 'Service fee',
    total: 'Total',
    couponHint: 'Have a discount code?',
    apply: 'Apply',
    cartLabelEmpty: 'Cart',
    cartLabelTpl: 'Cart, {count} {unit}',
    viewCartTpl: 'View the cart — {count} {unit}',
    itemOne: 'item',
    itemMany: 'items',
    currencySuffix: 'EGP',
    decreaseTpl: 'One {name} less',
    increaseTpl: 'One {name} more',
    couponUnknown: 'That discount code is not right.',
  );
}
