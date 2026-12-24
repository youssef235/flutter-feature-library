import 'package:app_core/app_core.dart';

/// The words the cart draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and the cart used to answer in
/// Arabic whatever that choice said. Every word the customer reads lives here
/// now: a screen asks [forAppLanguage] (or the strings it was mounted with)
/// instead of holding a literal.
///
/// The pattern is the one `features/store_catalog` established: one class, `ar`
/// and `en`, and a getter that reads [AppMoney.language]. Batches move screens
/// over one at a time; a screen that still holds a literal is a screen this
/// file has not reached yet, not a decision.
final class StoreCartStrings {
  const StoreCartStrings({
    required this.error,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyHint,
    required this.emptyAction,
    required this.freeShipping,
    required this.remainingForFreeShippingTpl,
    required this.deleteItemTpl,
    required this.sizeTpl,
    required this.fewerTpl,
    required this.moreTpl,
    required this.subtotal,
    required this.seasonDiscount,
    required this.couponDiscount,
    required this.shipping,
    required this.decidedAfterCity,
    required this.free,
    required this.total,
    required this.continueShopping,
    required this.title,
    required this.clear,
    required this.checkout,
    required this.couponCodeTpl,
    required this.couponApplied,
    required this.remove,
    required this.couponHint,
    required this.checking,
    required this.apply,
  });

  final String error;
  final String emptyTitle;
  final String emptyMessage;
  final String emptyHint;
  final String emptyAction;
  final String freeShipping;
  final String remainingForFreeShippingTpl;
  final String deleteItemTpl;
  final String sizeTpl;
  final String fewerTpl;
  final String moreTpl;
  final String subtotal;
  final String seasonDiscount;
  final String couponDiscount;
  final String shipping;
  final String decidedAfterCity;
  final String free;
  final String total;
  final String continueShopping;
  final String title;
  final String clear;
  final String checkout;
  final String couponCodeTpl;
  final String couponApplied;
  final String remove;
  final String couponHint;
  final String checking;
  final String apply;

  /// The strings for the app's own language.
  static StoreCartStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String remainingForFreeShipping(String n) =>
      remainingForFreeShippingTpl.replaceAll('{n}', n);
  String deleteItem(String name) => deleteItemTpl.replaceAll('{name}', name);
  String size(String s) => sizeTpl.replaceAll('{s}', s);
  String fewer(String name) => fewerTpl.replaceAll('{name}', name);
  String more(String name) => moreTpl.replaceAll('{name}', name);
  String couponCode(String code) => couponCodeTpl.replaceAll('{code}', code);

  static const StoreCartStrings ar = StoreCartStrings(
    error: 'حصل خطأ',
    emptyTitle: 'سلتك فاضية',
    emptyMessage: 'لسه مضفتش أي منتج.',
    emptyHint: 'اتفرج على المنتجات، وأي حاجة تضيفها هتلاقيها هنا.',
    emptyAction: 'اتفرج على المنتجات',
    freeShipping: 'الشحن المجاني',
    remainingForFreeShippingTpl: 'فاضل {n}',
    deleteItemTpl: 'احذف {name}',
    sizeTpl: 'مقاس {s}',
    fewerTpl: 'قلّل كمية {name}',
    moreTpl: 'زوّد كمية {name}',
    subtotal: 'المجموع الفرعي',
    seasonDiscount: 'خصم تخفيضات الموسم',
    couponDiscount: 'خصم كود الخصم',
    shipping: 'الشحن',
    decidedAfterCity: 'هيتحدد بعد اختيار المدينة',
    free: 'مجاني',
    total: 'الإجمالي',
    continueShopping: 'متابعة التسوق',
    title: 'سلة التسوق',
    clear: 'تفريغ',
    checkout: 'إتمام الشراء',
    couponCodeTpl: 'كود الخصم: {code}',
    couponApplied: 'كود خصم مطبّق',
    remove: 'إزالة',
    couponHint: 'كود الخصم',
    checking: 'بيتأكد…',
    apply: 'تطبيق',
  );

  static const StoreCartStrings en = StoreCartStrings(
    error: 'Something went wrong',
    emptyTitle: 'Your cart is empty',
    emptyMessage: 'You have not added anything yet.',
    emptyHint: 'Browse the products; anything you add shows up here.',
    emptyAction: 'Browse the products',
    freeShipping: 'Free shipping',
    remainingForFreeShippingTpl: '{n} to go',
    deleteItemTpl: 'Remove {name}',
    sizeTpl: 'Size {s}',
    fewerTpl: 'Fewer of {name}',
    moreTpl: 'More of {name}',
    subtotal: 'Subtotal',
    seasonDiscount: 'End of season discount',
    couponDiscount: 'Coupon discount',
    shipping: 'Shipping',
    decidedAfterCity: 'Set once you pick the city',
    free: 'Free',
    total: 'Total',
    continueShopping: 'Continue shopping',
    title: 'Shopping cart',
    clear: 'Empty',
    checkout: 'Checkout',
    couponCodeTpl: 'Coupon: {code}',
    couponApplied: 'Coupon applied',
    remove: 'Remove',
    couponHint: 'Coupon code',
    checking: 'Checking…',
    apply: 'Apply',
  );
}
