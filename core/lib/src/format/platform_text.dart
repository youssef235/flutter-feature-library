import 'app_money.dart';

/// The platform's own sentences, translated; the owner's words left alone.
///
/// The server composes a few labels out of the platform's words and its data:
/// "النهاردة — التوصيل المتوقع ٢٨ نوفمبر", "أمبارح — ٢ منتج", "اتسلم ١٢ نوفمبر".
/// Those are platform text, like a status, so an English app reads them in
/// English. Anything the dictionary does not know (a shop name, a product
/// name, a colour) passes through exactly as the server wrote it, which is
/// what the owner asked for: the platform's words translate, the owner's stay.
abstract final class PlatformText {
  /// The sentence in the app's language.
  static String of(String value) {
    if (AppMoney.language.isArabic) return value;
    if (value.isEmpty) return value;
    var s = AppMoney.normalizeDigits(value).replaceAll('،', ',');
    for (final entry in _phrases.entries) {
      s = s.replaceAll(entry.key, entry.value);
    }
    s = s.replaceAllMapped(
      _clock,
      (m) => '${m[1]} ${m[2] == 'ص' ? 'AM' : 'PM'}',
    );
    // "2 item" reads "2 items": the noun agrees with the count in front of it.
    s = s.replaceAllMapped(
      _countedItem,
      (m) => '${m[1]} item${m[1] == '1' ? '' : 's'}',
    );
    s = s.replaceAll(RegExp(r' {2,}'), ' ');
    return AppMoney.oneCount(s);
  }

  static final _countedItem = RegExp(r'(\d+)\s+item\b');

  /// "١٠:٢٤ ص" reads "10:24 AM" once the digits are Latin.
  static final _clock = RegExp(r'(\d{1,2}:\d{2})\s*([صم])');

  /// Longest first: "التوصيل المتوقع" has to win before "التوصيل".
  static const Map<String, String> _phrases = {
    // The platform's delivery wording.
    'التوصيل المتوقع': 'Expected delivery',
    'موعد التوصيل': 'Delivery time',
    'التوصيل': 'Delivery',
    'متوقع': 'Expected',
    'الاستلام': 'Pickup',
    'الشحن': 'Shipping',
    // Relative days the platform writes on its own labels.
    'النهاردة': 'Today',
    'اليوم': 'Today',
    'امبارح': 'Yesterday',
    'أمبارح': 'Yesterday',
    'أمس': 'Yesterday',
    'غدًا': 'Tomorrow',
    'غدا': 'Tomorrow',
    'بكرة': 'Tomorrow',
    // Months and weekdays: the platform's calendar, not the owner's words.
    'يناير': 'January',
    'فبراير': 'February',
    'مارس': 'March',
    'أبريل': 'April',
    'ابريل': 'April',
    'مايو': 'May',
    'يونيو': 'June',
    'يوليو': 'July',
    'أغسطس': 'August',
    'اغسطس': 'August',
    'سبتمبر': 'September',
    'أكتوبر': 'October',
    'اكتوبر': 'October',
    'نوفمبر': 'November',
    'ديسمبر': 'December',
    'السبت': 'Saturday',
    'الأحد': 'Sunday',
    'الاحد': 'Sunday',
    'الاثنين': 'Monday',
    'الإثنين': 'Monday',
    'الثلاثاء': 'Tuesday',
    'الأربعاء': 'Wednesday',
    'الاربعاء': 'Wednesday',
    'الخميس': 'Thursday',
    'الجمعة': 'Friday',
    // Counts the platform composes.
    'منتج واحد': '1 item',
    'قطعة واحدة': '1 item',
    'منتجات': 'items',
    'منتج': 'item',
    'قطع': 'items',
    'قطعة': 'item',
    // Statuses and the words around them.
    'اتسلمت': 'Delivered',
    'اتسلم': 'Delivered',
    'تم التسليم': 'Delivered',
    'تم التوصيل': 'Delivered',
    'في الطريق': 'On the way',
    'قيد التحضير': 'Being prepared',
    'قيد التجهيز': 'Being prepared',
    'قيد التوصيل': 'Out for delivery',
    'قيد الشحن': 'Shipped',
    'بانتظار الدفع': 'Awaiting payment',
    'تم الإلغاء': 'Canceled',
    'ملغي': 'Canceled',
    'ملغى': 'Canceled',
    'مؤكد': 'Confirmed',
    'تم التأكيد': 'Confirmed',
    // Platform rows around a shipment.
    'رقم التتبع': 'Tracking number',
    'رقم الطلب': 'Order number',
    'حالة الشحنة': 'Shipment status',
    'شحنتك': 'Your shipment',
    'طلب رقم': 'Order',
  };
}
