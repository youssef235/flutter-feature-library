import 'package:app_core/app_core.dart';

/// The words the ordering screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class OrdersStrings {
  const OrdersStrings({
    required this.errorLoad,
    required this.errorConfirm,
    required this.startFromCart,
    required this.deliveryAddress,
    required this.addDeliveryAddress,
    required this.requiredToOrder,
    required this.paymentMethod,
    required this.cashOnDelivery,
    required this.paymentCash,
    required this.notesHint,
    required this.confirmOrderTpl,
    required this.checkoutTitle,
    required this.change,
    required this.noRecentOrder,
    required this.trackNow,
    required this.backHome,
    required this.orderReceived,
    required this.confirmPickupBody,
    required this.confirmDeliveryBody,
    required this.stepOrdered,
    required this.stepReadyPickup,
    required this.stepPreparing,
    required this.stepDelivering,
    required this.itemsCount,
    required this.itemsCountTpl,
    required this.itemsCountOneTpl,
    required this.paidTotal,
    required this.pickupFrom,
    required this.branch,
    required this.deliverTo,
    required this.prepTime,
    required this.expectedArrival,
    required this.courier,
    required this.courierSoon,
    required this.fifteenMin,
    required this.thirtyMin,
    required this.paidOnlineStep,
    required this.pickOrder,
    required this.orderWord,
    required this.itemsHeadingTpl,
    required this.addressFact,
    required this.paymentFact,
    required this.paymentStatusFact,
    required this.paidOk,
    required this.notesFact,
    required this.trackOrder,
    required this.reorder,
    required this.help,
    required this.orderDetailTitle,
    required this.courierOnWay,
    required this.readyPickupBranch,
    required this.chat,
    required this.call,
    required this.noTracking,
    required this.noOrders,
    required this.noOrdersHint,
    required this.noPastOrders,
    required this.latestPast,
    required this.myOrders,
    required this.tabOngoing,
    required this.tabPast,
    required this.deliverySpeed,
    required this.subtotal,
    required this.discountTpl,
    required this.deliveryTpl,
    required this.serviceFee,
    required this.total,
    required this.deliveryAndService,
    required this.liveTracking,
    required this.rate,
    required this.details,
    required this.speedFast,
    required this.speedFastEta,
    required this.speedNormal,
    required this.speedNormalEta,
    required this.speedPickup,
    required this.speedPickupEta,
    required this.statusPreparing,
    required this.statusOnTheWay,
    required this.statusDelivered,
    required this.statusCancelled,
    required this.readyPickup,
    required this.itemsJoin,
  });

  final String errorLoad;
  final String errorConfirm;
  final String startFromCart;
  final String deliveryAddress;
  final String addDeliveryAddress;
  final String requiredToOrder;
  final String paymentMethod;
  final String cashOnDelivery;

  /// The payment method's own name, on the checkout row: «الدفع عند الاستلام».
  final String paymentCash;
  final String notesHint;
  final String confirmOrderTpl;
  final String checkoutTitle;
  final String change;
  final String noRecentOrder;
  final String trackNow;
  final String backHome;
  final String orderReceived;
  final String confirmPickupBody;
  final String confirmDeliveryBody;
  final String stepOrdered;
  final String stepReadyPickup;
  final String stepPreparing;
  final String stepDelivering;
  final String itemsCount;
  final String itemsCountTpl;
  final String itemsCountOneTpl;
  final String paidTotal;
  final String pickupFrom;
  final String branch;
  final String deliverTo;
  final String prepTime;
  final String expectedArrival;
  final String courier;
  final String courierSoon;
  final String fifteenMin;
  final String thirtyMin;
  final String paidOnlineStep;
  final String pickOrder;
  final String orderWord;
  final String itemsHeadingTpl;
  final String addressFact;
  final String paymentFact;
  final String paymentStatusFact;
  final String paidOk;
  final String notesFact;
  final String trackOrder;
  final String reorder;
  final String help;
  final String orderDetailTitle;
  final String courierOnWay;
  final String readyPickupBranch;
  final String chat;
  final String call;
  final String noTracking;
  final String noOrders;
  final String noOrdersHint;
  final String noPastOrders;
  final String latestPast;
  final String myOrders;
  final String tabOngoing;
  final String tabPast;
  final String deliverySpeed;
  final String subtotal;
  final String discountTpl;
  final String deliveryTpl;
  final String serviceFee;
  final String total;
  final String deliveryAndService;
  final String liveTracking;
  final String rate;
  final String details;
  final String speedFast;
  final String speedFastEta;
  final String speedNormal;
  final String speedNormalEta;
  final String speedPickup;
  final String speedPickupEta;
  final String statusPreparing;
  final String statusOnTheWay;
  final String statusDelivered;
  final String statusCancelled;
  final String readyPickup;
  final String itemsJoin;

  /// The strings for the app's own language.
  static OrdersStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String confirmOrder(String p) => confirmOrderTpl.replaceAll('{p}', p);
  String itemsHeading(String n) => itemsHeadingTpl.replaceAll('{n}', n);

  /// «1 item», not «1 items»: a count of one takes the singular noun.
  String itemsCountValue(String n) =>
      (n == '1' || n == '١' ? itemsCountOneTpl : itemsCountTpl).replaceAll(
        '{n}',
        n,
      );
  String discount(String c) => discountTpl.replaceAll('{c}', c);
  String delivery(String s) => deliveryTpl.replaceAll('{s}', s);

  static const OrdersStrings ar = OrdersStrings(
    errorLoad: 'لا يمكننا جلب طلباتك الآن. جرّب مجددًا.',
    errorConfirm: 'لا يمكننا تأكيد الطلب الآن. جرّب مجددًا.',
    startFromCart: 'ابدأ الطلب من السلة',
    deliveryAddress: 'عنوان التوصيل',
    addDeliveryAddress: 'أضف عنوان التوصيل',
    requiredToOrder: 'مطلوب لإتمام الطلب',
    paymentMethod: 'طريقة الدفع',
    cashOnDelivery: 'ادفع نقدًا عند وصول الطلب',
    paymentCash: 'الدفع عند الاستلام',
    notesHint: 'ملاحظات للمطعم أو الطيار (اختياري)...',
    confirmOrderTpl: 'تأكيد الطلب — {p}',
    checkoutTitle: 'إتمام الطلب',
    change: 'تغيير',
    noRecentOrder: 'لا يوجد طلب حديث',
    trackNow: 'تتبع الطلب مباشرة',
    backHome: 'العودة للرئيسية',
    orderReceived: 'تم استلام طلبك!',
    confirmPickupBody:
        'أكّد المطعم طلبك وبدأ التحضير.\n'
        'سنرسل لك إشعارًا أول ما يصبح طلبك جاهزًا للاستلام.',
    confirmDeliveryBody:
        'أكّد المطعم طلبك وبدأ التحضير.\n'
        'سنرسل لك إشعارًا أول ما يتحرك الطيار.',
    stepOrdered: 'تم الطلب',
    stepReadyPickup: 'جاهز للاستلام',
    stepPreparing: 'التحضير',
    stepDelivering: 'التوصيل',
    itemsCount: 'عدد الأصناف',
    itemsCountTpl: '{n} أصناف',
    itemsCountOneTpl: 'صنف واحد',
    paidTotal: 'الإجمالي المدفوع',
    pickupFrom: 'الاستلام من',
    branch: 'الفرع',
    deliverTo: 'التوصيل إلى',
    prepTime: 'وقت التحضير',
    expectedArrival: 'الوصول المتوقع',
    courier: 'الطيار',
    courierSoon: 'يُخصص قريبًا',
    fifteenMin: '١٥ دقيقة',
    thirtyMin: '٣٠ دقيقة',
    paidOnlineStep: 'اتدفع أونلاين',
    pickOrder: 'اختار طلب من السجل',
    orderWord: 'طلب',
    itemsHeadingTpl: 'الأصناف ({n})',
    addressFact: 'العنوان',
    paymentFact: 'الدفع',
    paymentStatusFact: 'حالة الدفع',
    paidOk: 'تم الدفع بنجاح',
    notesFact: 'ملاحظات',
    trackOrder: 'تتبع الطلب',
    reorder: 'إعادة الطلب',
    help: 'مساعدة',
    orderDetailTitle: 'تفاصيل الطلب',
    courierOnWay: 'الطيار في الطريق إليك',
    readyPickupBranch: 'طلبك جاهز للاستلام من الفرع',
    chat: 'راسل',
    call: 'اتصل',
    noTracking: 'لا يوجد تتبع متاح لهذا الطلب',
    noOrders: 'لا توجد طلبات هنا بعد',
    noOrdersHint: 'عند الطلب من أي مطعم، سيظهر الطلب هنا.',
    noPastOrders: 'لا توجد طلبات مكتملة حتى الآن.',
    latestPast: 'أحدث الطلبات السابقة',
    myOrders: 'طلباتي',
    tabOngoing: 'جارية',
    tabPast: 'سابقة',
    deliverySpeed: 'سرعة التوصيل',
    subtotal: 'المجموع الفرعي',
    discountTpl: 'الخصم ({c})',
    deliveryTpl: 'التوصيل ({s})',
    serviceFee: 'رسوم الخدمة',
    total: 'الإجمالي',
    deliveryAndService: 'التوصيل + الخدمة',
    liveTracking: 'تتبع مباشر',
    rate: 'قيم',
    details: 'التفاصيل',
    speedFast: 'سريع',
    speedFastEta: 'من ٢٥ لـ ٣٥ دقيقة',
    speedNormal: 'عادي',
    speedNormalEta: 'من ٤٥ لـ ٦٠ دقيقة',
    speedPickup: 'استلام من الفرع',
    speedPickupEta: '١٥ دقيقة',
    statusPreparing: 'قيد التحضير',
    statusOnTheWay: 'في الطريق',
    statusDelivered: 'تم التسليم',
    statusCancelled: 'ملغي',
    readyPickup: 'جاهز للاستلام',
    itemsJoin: '، ',
  );

  static const OrdersStrings en = OrdersStrings(
    errorLoad: 'We cannot load your orders now. Try again.',
    errorConfirm: 'We cannot confirm the order now. Try again.',
    startFromCart: 'Start the order from the cart',
    deliveryAddress: 'Delivery address',
    addDeliveryAddress: 'Add the delivery address',
    requiredToOrder: 'Needed to finish the order',
    paymentMethod: 'Payment method',
    cashOnDelivery: 'Pay cash when the order arrives',
    paymentCash: 'Cash on delivery',
    // Measured on a 320-wide phone: the long form was cut to «…(opti…».
    notesHint: 'A note for the restaurant (optional)...',
    confirmOrderTpl: 'Confirm the order — {p}',
    checkoutTitle: 'Checkout',
    change: 'Change',
    noRecentOrder: 'No recent order',
    trackNow: 'Track the order live',
    backHome: 'Back to the home page',
    orderReceived: 'We have your order!',
    confirmPickupBody:
        'The restaurant confirmed your order and started cooking.\n'
        'We will notify you the moment it is ready to collect.',
    confirmDeliveryBody:
        'The restaurant confirmed your order and started cooking.\n'
        'We will notify you the moment the courier sets off.',
    stepOrdered: 'Ordered',
    stepReadyPickup: 'Ready to collect',
    stepPreparing: 'Preparing',
    stepDelivering: 'Out for delivery',
    itemsCount: 'Items',
    itemsCountTpl: '{n} items',
    itemsCountOneTpl: '{n} item',
    paidTotal: 'Total paid',
    pickupFrom: 'Collect from',
    branch: 'The branch',
    deliverTo: 'Deliver to',
    prepTime: 'Preparation time',
    expectedArrival: 'Expected arrival',
    courier: 'Courier',
    courierSoon: 'Assigned soon',
    fifteenMin: '15 minutes',
    thirtyMin: '30 minutes',
    paidOnlineStep: 'Paid online',
    pickOrder: 'Pick an order from the history',
    orderWord: 'Order',
    itemsHeadingTpl: 'Items ({n})',
    addressFact: 'Address',
    paymentFact: 'Payment',
    paymentStatusFact: 'Payment status',
    paidOk: 'Payment went through',
    notesFact: 'Notes',
    trackOrder: 'Track the order',
    reorder: 'Order again',
    help: 'Help',
    orderDetailTitle: 'Order details',
    courierOnWay: 'The courier is on the way',
    readyPickupBranch: 'Your order is ready to collect from the branch',
    chat: 'Message',
    call: 'Call',
    noTracking: 'No tracking for this order',
    noOrders: 'No orders here yet',
    noOrdersHint: 'When you order from a restaurant, it shows up here.',
    noPastOrders: 'No finished orders yet.',
    latestPast: 'Latest past orders',
    myOrders: 'My orders',
    tabOngoing: 'Ongoing',
    tabPast: 'Past',
    deliverySpeed: 'Delivery speed',
    subtotal: 'Subtotal',
    discountTpl: 'Discount ({c})',
    deliveryTpl: 'Delivery ({s})',
    serviceFee: 'Service fee',
    total: 'Total',
    deliveryAndService: 'Delivery + service',
    liveTracking: 'Live tracking',
    rate: 'Rate',
    details: 'Details',
    speedFast: 'Fast',
    speedFastEta: '25 to 35 minutes',
    speedNormal: 'Standard',
    speedNormalEta: '45 to 60 minutes',
    speedPickup: 'Collect from the branch',
    speedPickupEta: '15 minutes',
    statusPreparing: 'Preparing',
    statusOnTheWay: 'On the way',
    statusDelivered: 'Delivered',
    statusCancelled: 'Canceled',
    readyPickup: 'Ready to collect',
    itemsJoin: ', ',
  );
}
