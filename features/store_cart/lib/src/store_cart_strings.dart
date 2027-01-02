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
    required this.notFound,
    required this.couponNotFound,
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
    required this.orderConfirmed,
    required this.orderNumberTpl,
    required this.totalWithTpl,
    required this.backToHome,
    required this.emptyCart,
    required this.confirmOrder,
    required this.confirmOrderWithTotalTpl,
    required this.shippingAddress,
    required this.homeAddress,
    required this.noAddressYet,
    required this.change,
    required this.pickupMethod,
    required this.deliveryCity,
    required this.ownerNoCities,
    required this.noCityChosen,
    required this.ownerNoCitiesNoDelivery,
    required this.pickCityForPrice,
    required this.pickupNeedsNoCity,
    required this.deliveryPrice,
    required this.choose,
    required this.paymentMethod,
    required this.cashOnDeliveryOption,
    required this.productsCountTpl,
    required this.piecesEachTpl,
    required this.pickupFromBranch,
    required this.shipDelivery,
    required this.shipDeliveryEta,
    required this.shipPickup,
    required this.shipPickupEta,
    required this.noCitiesYet,
    required this.cancel,
    required this.newAddressHint,
    required this.addressPhoneLabel,
    required this.addressPhoneHint,
    required this.addressPhoneRequired,
    required this.save,
    required this.addressNotSavedTpl,
    required this.writeCouponFirst,
    required this.writeAddressFirst,
    required this.pickCityFirst,
    required this.emptyCartAddFirst,
    required this.cannotConfirmNow,
    required this.serverNoAnswer,
  });

  final String error;

  /// A cart, line or order the server no longer has.
  final String notFound;

  /// A coupon code the server does not honour.
  final String couponNotFound;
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

  // The checkout.
  final String orderConfirmed;
  final String orderNumberTpl;
  final String totalWithTpl;
  final String backToHome;
  final String emptyCart;
  final String confirmOrder;
  final String confirmOrderWithTotalTpl;
  final String shippingAddress;
  final String homeAddress;
  final String noAddressYet;
  final String change;
  final String pickupMethod;
  final String deliveryCity;
  final String ownerNoCities;
  final String noCityChosen;
  final String ownerNoCitiesNoDelivery;
  final String pickCityForPrice;
  final String pickupNeedsNoCity;
  final String deliveryPrice;
  final String choose;
  final String paymentMethod;
  final String cashOnDeliveryOption;
  final String productsCountTpl;
  final String piecesEachTpl;
  final String pickupFromBranch;

  // The two ways an order reaches the customer, as the order screens say them.
  final String shipDelivery;
  final String shipDeliveryEta;
  final String shipPickup;
  final String shipPickupEta;
  final String noCitiesYet;
  final String cancel;
  final String newAddressHint;

  /// The courier's number: a delivery with no number is one the pharmacy
  /// cannot make.
  final String addressPhoneLabel;
  final String addressPhoneHint;
  final String addressPhoneRequired;
  final String save;

  // The words the cubit says when a tap cannot go through.
  final String addressNotSavedTpl;
  final String writeCouponFirst;
  final String writeAddressFirst;
  final String pickCityFirst;
  final String emptyCartAddFirst;
  final String cannotConfirmNow;
  final String serverNoAnswer;

  /// The strings for the app's own language.
  static StoreCartStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String remainingForFreeShipping(String n) =>
      remainingForFreeShippingTpl.replaceAll('{n}', n);
  String deleteItem(String name) =>
      deleteItemTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String size(String s) => sizeTpl.replaceAll('{s}', s);
  String fewer(String name) =>
      fewerTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String more(String name) =>
      moreTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String couponCode(String code) => couponCodeTpl.replaceAll('{code}', code);
  String orderNumber(String n) => orderNumberTpl.replaceAll('{n}', n);
  String addressNotSaved(String e) => addressNotSavedTpl.replaceAll('{e}', e);
  String totalWith(String v) => totalWithTpl.replaceAll('{v}', v);
  String confirmOrderWithTotal(String v) =>
      confirmOrderWithTotalTpl.replaceAll('{v}', v);
  String productsCount(String n) => productsCountTpl.replaceAll('{n}', n);
  String piecesEach(String q, String p) =>
      piecesEachTpl.replaceAll('{q}', q).replaceAll('{p}', p);

  static const StoreCartStrings ar = StoreCartStrings(
    error: 'حصل خطأ',
    notFound: 'هذا غير موجود',
    couponNotFound: 'هذا الكود غير موجود',
    emptyTitle: 'سلتك فاضية',
    emptyMessage: 'لم تُضف أي منتج بعد.',
    emptyHint: 'تصفّح المنتجات، وكل ما تضيفه ستجده هنا.',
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
    decidedAfterCity: 'يُحدَّد بعد اختيار المدينة',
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
    orderConfirmed: 'تم تأكيد طلبك',
    orderNumberTpl: 'رقم الطلب {n}',
    totalWithTpl: 'الإجمالي {v}',
    backToHome: 'العودة للرئيسية',
    emptyCart: 'السلة فاضية',
    confirmOrder: 'تأكيد الطلب',
    confirmOrderWithTotalTpl: 'تأكيد الطلب — {v}',
    shippingAddress: 'عنوان الشحن',
    homeAddress: 'المنزل',
    noAddressYet: 'لا يوجد عنوان بعد — اضغط تغيير',
    change: 'تغيير',
    pickupMethod: 'طريقة الاستلام',
    deliveryCity: 'مدينة التوصيل',
    ownerNoCities:
        'لم يضف المالك مدن توصيل بعد، فيكون الطلب استلامًا من الفرع.',
    noCityChosen: 'لا توجد مدينة مختارة',
    ownerNoCitiesNoDelivery:
        'لم يضف المالك مدن توصيل بعد، والتوصيل لا يعمل دون مدينة.',
    pickCityForPrice: 'اختر المدينة لحساب سعر التوصيل.',
    pickupNeedsNoCity: 'الاستلام من الفرع لا يحتاج إلى مدينة.',
    deliveryPrice: 'سعر التوصيل',
    choose: 'اختار',
    paymentMethod: 'طريقة الدفع',
    cashOnDeliveryOption: 'الدفع عند الاستلام',
    productsCountTpl: 'المنتجات ({n})',
    piecesEachTpl: '{q} قطع · {p} للقطعة',
    pickupFromBranch: 'استلام من الفرع',
    shipDelivery: 'توصيل',
    shipDeliveryEta: 'من ٢ لـ ٣ أيام',
    shipPickup: 'استلام من الفرع',
    shipPickupEta: 'نفس اليوم',
    noCitiesYet: 'لا توجد مدن توصيل بعد. على صاحب المتجر إضافة مدينة أولًا.',
    cancel: 'إلغاء',
    newAddressHint: 'عنوان جديد: الشارع، رقم المبنى، علامة مميزة',
    addressPhoneLabel: 'رقم الموبايل للتوصيل',
    addressPhoneHint: 'مثال: 01012345678',
    addressPhoneRequired: 'اكتب رقم موبايل لوصول الطلب؛ المندوب سيتصل بك عليه.',
    save: 'حفظ',
    addressNotSavedTpl:
        'وُضع العنوان لهذا الطلب، لكنه لم يُحفظ في قائمة العناوين ({e})',
    writeCouponFirst: 'اكتب كود الخصم الأول',
    writeAddressFirst: 'اكتب عنوان الشحن أولًا، ليصل الطلب بشكل صحيح.',
    pickCityFirst: 'اختار مدينة التوصيل الأول.',
    emptyCartAddFirst: 'السلة فاضية. ضيف منتج الأول وبعدين أكد الطلب.',
    cannotConfirmNow:
        'لا يمكننا تأكيد الطلب الآن. أغلق التطبيق وافتحه وجرّب مجددًا.',
    serverNoAnswer: 'لم يستجب السيرفر للطلب. جرّب تأكيد الطلب مجددًا.',
  );

  static const StoreCartStrings en = StoreCartStrings(
    error: 'Something went wrong',
    notFound: 'That item is not there',
    couponNotFound: 'That code is not there',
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
    orderConfirmed: 'Your order is confirmed',
    orderNumberTpl: 'Order number {n}',
    totalWithTpl: 'Total {v}',
    backToHome: 'Back to the home page',
    emptyCart: 'Your cart is empty',
    confirmOrder: 'Confirm the order',
    confirmOrderWithTotalTpl: 'Confirm the order — {v}',
    shippingAddress: 'Shipping address',
    homeAddress: 'Home',
    noAddressYet: 'No address yet — tap change',
    change: 'Change',
    pickupMethod: 'Pickup method',
    deliveryCity: 'Delivery city',
    ownerNoCities:
        'The owner has not added delivery cities, so the order is picked up at the branch.',
    noCityChosen: 'No city chosen',
    ownerNoCitiesNoDelivery:
        'The owner has not added delivery cities, and delivery needs one.',
    pickCityForPrice: 'Pick the city so the delivery price is known.',
    pickupNeedsNoCity: 'Picking up from the branch needs no city.',
    deliveryPrice: 'Delivery costs',
    choose: 'Choose',
    paymentMethod: 'Payment method',
    cashOnDeliveryOption: 'Cash on delivery',
    productsCountTpl: 'Products ({n})',
    piecesEachTpl: '{q} items · {p} each',
    pickupFromBranch: 'Pick up from the branch',
    shipDelivery: 'Delivery',
    shipDeliveryEta: '2-3 days',
    shipPickup: 'Pick up from the branch',
    shipPickupEta: 'Today',
    noCitiesYet:
        'No delivery cities yet. The store owner has to add one first.',
    cancel: 'Cancel',
    newAddressHint: 'New address: street, building number, a landmark',
    addressPhoneLabel: 'Delivery phone number',
    addressPhoneHint: 'For example 01012345678',
    addressPhoneRequired:
        'Add a mobile number so the order can reach you; the courier calls it.',
    save: 'Save',
    addressNotSavedTpl:
        'The address is on this order but did not join the saved list ({e})',
    writeCouponFirst: 'Type the coupon code first',
    writeAddressFirst: 'Type the shipping address first so the order arrives.',
    pickCityFirst: 'Pick the delivery city first.',
    emptyCartAddFirst:
        'The cart is empty. Add a product first, then confirm the order.',
    cannotConfirmNow:
        'We cannot confirm the order now. Close the app, open it, and try again.',
    serverNoAnswer:
        'The server did not answer the order. Try confirming again.',
  );
}
