import 'package:app_core/app_core.dart';

/// The words the payment screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class StorePaymentStrings {
  const StorePaymentStrings({
    required this.error,
    required this.orderConfirmed,
    required this.paid,
    required this.cashOnDelivery,
    required this.installmentsOnTpl,
    required this.paying,
    required this.pay,
    required this.payAmountTpl,
    required this.title,
    required this.orderTotal,
    required this.invoiceDetails,
    required this.cardTitle,
    required this.cardSubtitle,
    required this.cashTitle,
    required this.cashSubtitle,
    required this.comingSoon,
    required this.installmentsTitle,
    required this.choiceSavedCard,
    required this.choiceWallet,
    required this.choiceInstallments,
    required this.monthOne,
    required this.monthTwo,
    required this.monthsTpl,
    required this.cardEndingTpl,
    required this.wallet,
    required this.cardExpiryTpl,
    required this.walletInstantTpl,
    required this.paymentFailed,
    required this.nothingCharged,
    required this.noPaymentYet,
    required this.chooseAndPay,
    required this.preparing,
    required this.oneSecond,
    required this.payingNow,
    required this.waitingGateway,
    required this.paidConfirmed,
    required this.orderConfirmedShort,
    required this.paymentRejected,
    required this.gatewayRejected,
    required this.paymentCanceled,
    required this.noAmountCharged,
    required this.stillWaiting,
    required this.checkOrders,
    required this.retry,
    required this.intentFailed,
    required this.notFound,
    required this.gatewayDeclined,
    required this.gatewayUnexpected,
    required this.gatewayUnreachable,
    required this.orderNotOnServer,
    required this.amountOutOfRange,
    required this.currencyThree,
    required this.descriptionTooLong,
    required this.intentNotFound,
    required this.paymentServiceDown,
  });

  final String error;
  final String orderConfirmed;
  final String paid;
  final String cashOnDelivery;
  final String installmentsOnTpl;
  final String paying;
  final String pay;
  final String payAmountTpl;
  final String title;
  final String orderTotal;
  final String invoiceDetails;
  final String cardTitle;
  final String cardSubtitle;
  final String cashTitle;
  final String cashSubtitle;
  final String comingSoon;
  final String installmentsTitle;
  final String choiceSavedCard;
  final String choiceWallet;
  final String choiceInstallments;
  final String monthOne;
  final String monthTwo;
  final String monthsTpl;
  final String cardEndingTpl;
  final String wallet;
  final String cardExpiryTpl;
  final String walletInstantTpl;
  final String paymentFailed;
  final String nothingCharged;
  final String noPaymentYet;
  final String chooseAndPay;
  final String preparing;
  final String oneSecond;
  final String payingNow;
  final String waitingGateway;
  final String paidConfirmed;
  final String orderConfirmedShort;
  final String paymentRejected;
  final String gatewayRejected;
  final String paymentCanceled;
  final String noAmountCharged;
  final String stillWaiting;
  final String checkOrders;
  final String retry;
  final String intentFailed;
  final String notFound;
  final String gatewayDeclined;
  final String gatewayUnexpected;
  final String gatewayUnreachable;
  final String orderNotOnServer;
  final String amountOutOfRange;
  final String currencyThree;
  final String descriptionTooLong;
  final String intentNotFound;
  final String paymentServiceDown;

  /// The strings for the app's own language.
  static StorePaymentStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String installmentsOn(String m) => installmentsOnTpl.replaceAll('{m}', m);
  String payAmount(String p) => payAmountTpl.replaceAll('{p}', p);
  String months(String n) => AppMoney.oneCount(monthsTpl.replaceAll('{n}', n));
  String cardEnding(String n) => cardEndingTpl.replaceAll('{n}', n);
  String cardExpiry(String b, String e) =>
      cardExpiryTpl.replaceAll('{b}', b).replaceAll('{e}', e);
  String walletInstant(String b) => walletInstantTpl.replaceAll('{b}', b);

  /// «شهر» / «شهرين» / «٣ شهور»: Arabic counts the first two in words.
  String monthsLabel(int months, String digits) {
    if (months == 2) return monthTwo;
    if (months == 1) return monthOne;
    return monthsTpl.replaceAll('{n}', digits);
  }

  static const StorePaymentStrings ar = StorePaymentStrings(
    error: 'حصل خطأ',
    orderConfirmed: 'تم تأكيد الطلب',
    paid: 'تم الدفع بنجاح',
    cashOnDelivery: 'الدفع عند الاستلام',
    installmentsOnTpl: 'تقسيط على {m}',
    paying: 'جارٍ الدفع…',
    pay: 'ادفع',
    payAmountTpl: 'ادفع {p}',
    title: 'الدفع',
    orderTotal: 'إجمالي الطلب',
    invoiceDetails: 'تفاصيل الفاتورة',
    cardTitle: 'بطاقة',
    cardSubtitle: 'الدفع أونلاين على Paymob',
    cashTitle: 'الدفع عند الاستلام',
    cashSubtitle: 'كاش أو بطاقة للمندوب',
    comingSoon: 'غير متاح بعد',
    installmentsTitle: 'تقسيط',
    choiceSavedCard: 'البطاقة',
    choiceWallet: 'محفظة إلكترونية',
    choiceInstallments: 'تقسيط',
    monthOne: 'شهر',
    monthTwo: 'شهرين',
    monthsTpl: '{n} شهور',
    cardEndingTpl: 'البطاقة المنتهية بـ {n}',
    wallet: 'محفظة إلكترونية',
    cardExpiryTpl: '{b} — تنتهي {e}',
    walletInstantTpl: '{b} / انستاباي',
    paymentFailed: 'الدفع ما اتعملش',
    nothingCharged: 'لم يُخصم أي مبلغ، يمكنك المحاولة مجددًا',
    noPaymentYet: 'لا توجد عملية دفع بعد',
    chooseAndPay: 'اختار طريقة الدفع واضغط ادفع',
    preparing: 'بنجهز الدفع...',
    oneSecond: 'ثانية واحدة',
    payingNow: 'جاري الدفع',
    waitingGateway: 'مستنيين تأكيد البوابة، الشاشة بتتحدث لوحدها',
    paidConfirmed: 'تم الدفع بنجاح',
    orderConfirmedShort: 'تم تأكيد الطلب',
    paymentRejected: 'الدفع ما تمّش',
    gatewayRejected: 'رفضت البوابة العملية، يمكنك المحاولة مجددًا',
    paymentCanceled: 'أُلغي الدفع',
    noAmountCharged: 'لم يُخصم أي مبلغ',
    stillWaiting: 'بانتظار التأكيد',
    checkOrders: 'إذا دفعت بالفعل، ستظهر الحالة في الطلبات',
    retry: 'حاول مجددًا',
    intentFailed: 'الطلب غير مسجّل، ولا يمكننا بدء الدفع',
    notFound: 'هذا غير موجود',
    gatewayDeclined:
        'البوابة رفضت العملية. لم يُخصم أي مبلغ، جرّب مجددًا أو اختر الدفع عند الاستلام',
    gatewayUnexpected:
        'البوابة ردّت بشكل غير متوقع. لم يُخصم أي مبلغ، جرّب مجددًا',
    gatewayUnreachable:
        'لا يمكننا الوصول إلى البوابة الآن. لم يُخصم أي مبلغ، جرّب بعد قليل',
    orderNotOnServer: 'الطلب غير موجود على السيرفر، ولا يمكننا بدء الدفع',
    amountOutOfRange: 'المبلغ لازم يكون أكبر من صفر وأقل من الحد المسموح',
    currencyThree: 'العملة لازم تكون 3 حروف',
    descriptionTooLong: 'الوصف أطول من 200 حرف',
    intentNotFound: 'النيّة غير موجودة',
    paymentServiceDown: 'خدمة الدفع غير متاحة الآن',
  );

  static const StorePaymentStrings en = StorePaymentStrings(
    error: 'Something went wrong',
    orderConfirmed: 'Your order is confirmed',
    paid: 'Payment went through',
    cashOnDelivery: 'Cash on delivery',
    installmentsOnTpl: 'Instalments over {m}',
    paying: 'Paying…',
    pay: 'Pay',
    payAmountTpl: 'Pay {p}',
    title: 'Payment',
    orderTotal: 'Order total',
    invoiceDetails: 'Invoice details',
    cardTitle: 'Card',
    cardSubtitle: 'Pay online with Paymob',
    cashTitle: 'Cash on delivery',
    cashSubtitle: 'Cash or card to the courier',
    comingSoon: 'Not available yet',
    installmentsTitle: 'Instalments',
    choiceSavedCard: 'Card',
    choiceWallet: 'Wallet',
    choiceInstallments: 'Instalments',
    monthOne: 'month',
    monthTwo: '2 months',
    monthsTpl: '{n} months',
    cardEndingTpl: 'Card ending {n}',
    wallet: 'Wallet',
    cardExpiryTpl: '{b} — expires {e}',
    walletInstantTpl: '{b} / InstaPay',
    paymentFailed: 'The payment did not go through',
    nothingCharged: 'Nothing was charged; you can try again',
    noPaymentYet: 'No payment yet',
    chooseAndPay: 'Pick a method and press pay',
    preparing: 'Preparing the payment...',
    oneSecond: 'One second',
    payingNow: 'Paying',
    waitingGateway: 'Waiting on the gateway; the screen updates itself',
    paidConfirmed: 'Payment went through',
    orderConfirmedShort: 'The order is confirmed',
    paymentRejected: 'The payment did not complete',
    gatewayRejected: 'The gateway declined; you can try again',
    paymentCanceled: 'The payment was canceled',
    noAmountCharged: 'Nothing was charged',
    stillWaiting: 'Still waiting on the confirmation',
    checkOrders: 'If you already paid, the status shows in the orders',
    retry: 'Try again',
    intentFailed: 'The order is not recorded; the payment cannot start',
    notFound: 'That does not exist',
    gatewayDeclined:
        'The gateway declined. Nothing was charged; try again or choose cash on delivery',
    gatewayUnexpected:
        'The gateway answered unexpectedly. Nothing was charged; try again',
    gatewayUnreachable:
        'We cannot reach the gateway now. Nothing was charged; try in a while',
    orderNotOnServer:
        'The order is not on the server, so the payment cannot start',
    amountOutOfRange: 'The amount has to be above zero and under the limit',
    currencyThree: 'The currency has to be 3 letters',
    descriptionTooLong: 'The description is longer than 200 characters',
    intentNotFound: 'That payment intent does not exist',
    paymentServiceDown: 'The payment service is not available now',
  );
}
