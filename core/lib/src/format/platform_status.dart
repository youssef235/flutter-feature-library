import 'app_money.dart';

/// A status the platform owns, not the shop owner's content.
abstract final class PlatformStatus {
  /// The Arabic words the platform itself sends, and their English.
  static const Map<String, String> _english = {
    'في الطريق': 'On the way',
    'قيد التحضير': 'Being prepared',
    'قيد التجهيز': 'Being prepared',
    'قيد الشحن': 'Shipped',
    'خرج للتوصيل': 'Out for delivery',
    'اتسلم': 'Delivered',
    'تم التسليم': 'Delivered',
    'تم التوصيل': 'Delivered',
    'ملغي': 'Canceled',
    'ملغى': 'Canceled',
    'تم الإلغاء': 'Canceled',
    'قيد المراجعة': 'Under review',
    'مؤكد': 'Confirmed',
    // The owner's refund list: the stored step keeps its value, the label the
    // list shows reads فصحى.
    'يحتاج استرداد': 'Needs a refund',
    'محتاج استرداد': 'Needs a refund',
    'تم استرداد المبلغ': 'Refunded',
    'اترجعت': 'Refunded',
    'تم التأكيد': 'Confirmed',
    'مكتمل': 'Completed',
    'مكتملة': 'Completed',
    'جديد': 'New',
    'جديدة': 'New',
    'في الانتظار': 'Pending',
    'بانتظار الدفع': 'Awaiting payment',
    'مدفوع': 'Paid',
    'مسترجع': 'Refunded',
    // Shipment steps: the platform's own timeline, not the owner's words.
    'اتأكد الطلب': 'Order confirmed',
    'تم تأكيد الطلب': 'Order confirmed',
    'اتجهز واتسلم للشحن': 'Packed and handed to the courier',
    'تم التجهيز والتسليم للشحن': 'Packed and handed to the courier',
    'في الطريق إليك': 'On the way to you',
    'تم الشحن': 'Shipped',
    'وصل': 'Arrived',
    'قيد التوصيل': 'Out for delivery',
  };

  /// The status in the app's language.
  static String of(String value) {
    if (AppMoney.language.isArabic) return value;
    final word = _english[value.trim()];
    if (word == null) return value;
    // The digits inside a status follow the app's language too.
    return AppMoney.serverText(word);
  }
}
