import 'package:app_core/app_core.dart';

import 'domain/entities/store_order.dart';

/// The words the orders screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. Every word the customer reads lives
/// here now: a screen asks [forAppLanguage] (or the strings it was mounted
/// with) instead of holding a literal.
///
/// The pattern is the one `features/store_catalog` and `features/store_cart`
/// established: one class, `ar` and `en`, and a getter that reads
/// [AppMoney.language]. The order's own status label and ETA come from the
/// server as data; they are not here.
final class StoreOrdersStrings {
  const StoreOrdersStrings({
    required this.error,
    required this.myOrders,
    required this.emptyAll,
    required this.emptyTabTpl,
    required this.emptyMessage,
    required this.emptyHint,
    required this.emptyAction,
    required this.orderNumberTpl,
    required this.uploadPrescription,
    required this.trackOrder,
    required this.continueShopping,
    required this.confirmed,
    required this.thanksTpl,
    required this.thanksNoName,
    required this.orderNumberRow,
    required this.itemsCountRow,
    required this.paidTotalRow,
    required this.expectedDeliveryRow,
    required this.trackLive,
    required this.fromPackingToDoor,
    required this.shipmentStatusTpl,
    required this.trackingNumberTpl,
    required this.shipmentStatusTitle,
    required this.piecesTpl,
    required this.pieceOneTpl,
    required this.eachTpl,
    required this.subtotal,
    required this.seasonDiscount,
    required this.shipping,
    required this.total,
    required this.loadFailed,
    required this.notFound,
    required this.loadFailedNetwork,
    required this.tabAll,
    required this.tabPreparing,
    required this.tabAwaitingPayment,
    required this.tabOnTheWay,
    required this.tabDelivered,
    required this.tabCanceled,
  });

  final String error;
  final String myOrders;
  final String emptyAll;
  final String emptyTabTpl;
  final String emptyMessage;
  final String emptyHint;
  final String emptyAction;
  final String orderNumberTpl;
  final String uploadPrescription;
  final String trackOrder;
  final String continueShopping;
  final String confirmed;
  final String thanksTpl;
  final String thanksNoName;
  final String orderNumberRow;
  final String itemsCountRow;
  final String paidTotalRow;
  final String expectedDeliveryRow;
  final String trackLive;
  final String fromPackingToDoor;
  final String shipmentStatusTpl;
  final String trackingNumberTpl;
  final String shipmentStatusTitle;
  final String piecesTpl;
  final String pieceOneTpl;
  final String eachTpl;
  final String subtotal;
  final String seasonDiscount;
  final String shipping;
  final String total;
  final String loadFailed;
  final String notFound;
  final String loadFailedNetwork;
  final String tabAll;
  final String tabPreparing;
  final String tabAwaitingPayment;
  final String tabOnTheWay;
  final String tabDelivered;
  final String tabCanceled;

  /// The strings for the app's own language.
  static StoreOrdersStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String emptyTab(String tab) => emptyTabTpl.replaceAll('{tab}', tab);
  String orderNumber(String n) => orderNumberTpl.replaceAll('{n}', n);
  String thanks(String name) =>
      name.isEmpty ? thanksNoName : thanksTpl.replaceAll('{name}', name);
  String shipmentStatus(String s) => shipmentStatusTpl.replaceAll('{s}', s);
  String trackingNumber(String n) => trackingNumberTpl.replaceAll('{n}', n);

  /// «1 item», not «1 items»: a count of one takes the singular noun.
  String pieces(String n) =>
      (n == '1' || n == '١' ? pieceOneTpl : piecesTpl).replaceAll('{n}', n);
  String each(String p) => eachTpl.replaceAll('{p}', p);

  /// The word on a status chip's tab.
  String tabLabel(StoreOrdersTab tab) => switch (tab) {
    StoreOrdersTab.all => tabAll,
    StoreOrdersTab.preparing => tabPreparing,
    StoreOrdersTab.awaitingPayment => tabAwaitingPayment,
    StoreOrdersTab.onTheWay => tabOnTheWay,
    StoreOrdersTab.delivered => tabDelivered,
    StoreOrdersTab.canceled => tabCanceled,
  };

  static const StoreOrdersStrings ar = StoreOrdersStrings(
    error: 'حصل خطأ',
    myOrders: 'طلباتي',
    emptyAll: 'لا توجد طلبات بعد',
    emptyTabTpl: 'لا توجد طلبات {tab}',
    emptyMessage: 'أول ما تطلب شيئًا ستجده هنا مع متابعة توصيله.',
    emptyHint: 'ارجع إلى المتجر واختر ما يعجبك.',
    emptyAction: 'ارجع للمتجر',
    orderNumberTpl: 'طلب رقم {n}',
    uploadPrescription: 'ارفع صورة الروشتة',
    trackOrder: 'تتبع الطلب',
    continueShopping: 'متابعة التسوق',
    confirmed: 'تم تأكيد طلبك!',
    thanksTpl:
        'شكرًا يا {name}، سنجهّز طلبك ونشحنه في أقرب وقت، وسيصلك إشعار '
        'أول ما يتحرك.',
    thanksNoName:
        'شكرًا! سنجهّز طلبك ونشحنه في أقرب وقت، وسيصلك إشعار أول ما '
        'يتحرك.',
    orderNumberRow: 'رقم الطلب',
    itemsCountRow: 'عدد القطع',
    paidTotalRow: 'الإجمالي المدفوع',
    expectedDeliveryRow: 'التوصيل المتوقع',
    trackLive: 'تتبع شحنتك لحظة بلحظة',
    fromPackingToDoor: 'من التجهيز لحد باب البيت',
    shipmentStatusTpl: 'شحنتك {s}',
    trackingNumberTpl: 'رقم التتبع {n}',
    shipmentStatusTitle: 'حالة الشحنة',
    piecesTpl: '{n} قطع',
    pieceOneTpl: 'قطعة واحدة',
    eachTpl: '{p} للقطعة',
    subtotal: 'المجموع الفرعي',
    seasonDiscount: 'خصم التخفيضات',
    shipping: 'الشحن',
    total: 'الإجمالي',
    loadFailed: 'حدث خطأ في تحميل الطلبات. جرّب مجددًا.',
    notFound: 'هذا الطلب غير موجود',
    loadFailedNetwork:
        'لا يمكننا تحميل طلباتك الآن. تأكد من الشبكة وجرّب مجددًا.',
    tabAll: 'الكل',
    tabPreparing: 'قيد التحضير',
    tabAwaitingPayment: 'بانتظار الدفع',
    tabOnTheWay: 'قيد التوصيل',
    tabDelivered: 'تم التسليم',
    tabCanceled: 'ملغية',
  );

  static const StoreOrdersStrings en = StoreOrdersStrings(
    error: 'Something went wrong',
    myOrders: 'My orders',
    emptyAll: 'No orders yet',
    emptyTabTpl: 'No {tab} orders',
    emptyMessage: 'The first thing you order shows up here with its delivery.',
    emptyHint: 'Go back to the store and pick what you like.',
    emptyAction: 'Back to the store',
    orderNumberTpl: 'Order {n}',
    uploadPrescription: 'Upload the prescription photo',
    trackOrder: 'Track the order',
    continueShopping: 'Continue shopping',
    confirmed: 'Your order is confirmed!',
    thanksTpl:
        'Thank you {name}. We are preparing your order and will ship it '
        'soon; you get a notification the moment it moves.',
    thanksNoName:
        'Thank you! We are preparing your order and will ship it '
        'soon; you get a notification the moment it moves.',
    orderNumberRow: 'Order number',
    itemsCountRow: 'Items',
    paidTotalRow: 'Total paid',
    expectedDeliveryRow: 'Expected delivery',
    trackLive: 'Track your shipment as it moves',
    fromPackingToDoor: 'From packing to your door',
    shipmentStatusTpl: 'Your shipment is {s}',
    trackingNumberTpl: 'Tracking number {n}',
    shipmentStatusTitle: 'Shipment status',
    piecesTpl: '{n} items',
    pieceOneTpl: '{n} item',
    eachTpl: '{p} each',
    subtotal: 'Subtotal',
    seasonDiscount: 'Discounts',
    shipping: 'Shipping',
    total: 'Total',
    loadFailed: 'Loading the orders failed. Try again.',
    notFound: 'That order does not exist',
    loadFailedNetwork:
        'We cannot load your orders now. Check the connection '
        'and try again.',
    tabAll: 'All',
    tabPreparing: 'Preparing',
    tabAwaitingPayment: 'Awaiting payment',
    tabOnTheWay: 'On the way',
    tabDelivered: 'Delivered',
    tabCanceled: 'Canceled',
  );
}
