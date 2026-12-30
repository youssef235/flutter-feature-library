import 'app_money.dart';
import 'bidi.dart';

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
    final sentence = known(value);
    if (sentence != null) return sentence;
    var s = AppMoney.normalizeDigits(value).replaceAll('،', ',');
    for (final rule in _patterns) {
      s = s.replaceAllMapped(rule.$1, rule.$2);
    }
    for (final entry in _phrases.entries) {
      s = _replaceWord(s, entry.key, entry.value);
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
    // What is still Arabic in an English line is the owner's own words, and
    // they get their own run so the sentence keeps its order.
    return Bidi.isolateArabicRuns(AppMoney.oneCount(s));
  }

  /// The whole sentence in the app's language, or null when the dictionary
  /// does not know it.
  ///
  /// [of] rewrites an unknown string word by word, which is right for a
  /// sentence the server composed out of platform words and owner data. It is
  /// wrong for one fixed sentence a caller owns: a hint the dictionary has not
  /// learned yet would come out half translated. A caller with one sentence of
  /// its own asks here and keeps its own text when the answer is null.
  static String? known(String value) {
    if (AppMoney.language.isArabic || value.isEmpty) return null;
    final sentence =
        _sentences[value.trim()] ??
        _sentences[AppMoney.normalizeDigits(value).trim()];
    return sentence == null ? null : Bidi.isolateArabicRuns(sentence);
  }

  /// Replaces a whole word only: «الشحن» is not inside «الشحنة».
  static String _replaceWord(String text, String from, String to) {
    final pattern = RegExp(
      '(^|[^\\u0600-\\u06FF])${RegExp.escape(from)}(?![\\u0600-\\u06FF])',
    );
    return text.replaceAllMapped(pattern, (m) => '${m[1]}$to');
  }

  static final _countedItem = RegExp(r'(\d+)\s+item\b');

  /// "١٠:٢٤ ص" reads "10:24 AM" once the digits are Latin.
  /// The platform's own messages, whole. A message the dictionary does not
  /// know stays exactly as the server wrote it.
  static const Map<String, String> _sentences = {
    // The search bar's own words. A template ships a hint of its own
    // («دور على دوا أو منتج» for a pharmacy), and the host hands it to the
    // store as `searchHint`; it is the platform's copy, not the owner's, so an
    // English app reads it in English. Measured 30 Dec 2026: the pharmacy home
    // in an English preview still said «دور على دوا أو منتج».
    'دور على دوا أو منتج': 'Search for a medicine or a product',
    'دور على قطعة أو ماركة': 'Search for a piece or a brand',
    'طلبك بيتجهز': 'Your order is being prepared',
    'جهزنا طلبك وبيتجهز للشحن — التوصيل من 2 لـ 4 أيام عمل':
        'We packed your order and it is ready to ship — delivery in 2 to 4 '
        'working days',
    'طلبك خرج للتوصيل': 'Your order is out for delivery',
    'الشحنة مع شركة التوصيل، وهتوصلك خلال يومين':
        'The shipment is with the courier and reaches you in two days',
    'طلبك اتسلّم': 'Your order was delivered',
    'نتمنى المقاس عجبك — قيّم تجربتك وساعدنا نحسّن':
        'We hope the fit works — rate your experience and help us improve',
    'عرض على الأحذية بدأ': 'A sale on shoes has started',
    'خصومات لحد 30٪ على الأحذية الرياضية': 'Up to 30% off sports shoes',
    'استبدال: خصم 25 ج.م': 'Redeemed: 25 EGP discount',
    // The loyalty wallet: the platform's own rewards and tier perks.
    'خصم 25 ج على طلبك': '25 EGP off your order',
    'يُطبق على أي مطعم': 'Works at any restaurant',
    'توصيل مجاني لمدة أسبوع': 'Free delivery for a week',
    'كل الطلبات بلا رسوم توصيل': 'Every order with no delivery fee',
    'وجبة مجانية من المنيو': 'A free meal from the menu',
    'تتفتح عند 1200 نقطة': 'Unlocks at 1200 points',
    'البلاتيني: توصيل مجاني دائم + عروض حصرية':
        'Platinum: free delivery for life + exclusive offers',
    'الذهبي: عروض أسبوعية خاصة': 'Gold: weekly special offers',
    // What a support agent says: the platform's words, the shop's brand left
    // inside them as written.
    'أهلًا، معك سارة من الدعم. كيف أساعدك؟':
        'Hello, this is Sara from support. What can I help you with?',
    'أهلًا يا فندم، معاك سارة من الدعم. أقدر أساعدك في إيه؟':
        'Hello, this is Sara from support. What can I help you with?',
    'حقك علينا والله. الطيار عنده زحمة في التحرير، هيوصل خلال 8 دقايق كحد '
            'أقصى. وضفنا 50 نقطة ولاء لحسابك تعويض':
        'Our apologies. The courier is stuck in traffic in Downtown and '
        'arrives within 8 minutes at most. We added 50 loyalty points to '
        'your account as a make-good',
    'وصلنا استفسارك عن الطلب يا فندم، جاري مراجعته مع المطعم وهنرد عليك خلال '
            'دقيقة.':
        'We have your question about the order and are checking it with the '
        'restaurant; you will hear back within a minute.',
    'حقك علينا. لو الخصم اتم بالغلط هيرجع خلال من 3 لـ 5 أيام عمل، وجاري '
            'مراجعة العملية دلوقتي.':
        'Our apologies. If the discount went through by mistake it comes back '
        'within 3 to 5 working days, and we are reviewing the charge now.',
    'شكرًا لتواصلك معنا. سيرد عليك فريق الدعم خلال دقيقة.':
        'Thank you for reaching out. The support team answers within a minute.',
    'شكرًا لتواصلك معانا يا فندم. فريق الدعم هيرد عليك خلال دقيقة.':
        'Thank you for reaching out. The support team answers within a minute.',
    'أتحقق من حالة الشحنة الآن، وسأرد عليك بآخر تحديث خلال دقيقة.':
        'I am checking the shipment now and will come back with the latest '
        'update within a minute.',
    'بشيك على حالة الشحنة دلوقتي يا فندم، هرد عليك بآخر تحديث خلال دقيقة.':
        'I am checking the shipment now and will come back with the latest '
        'update within a minute.',
    'تقدر تطلب الإرجاع من صفحة الطلب خلال 14 يوم من الاستلام، وأنا أقدر '
            'أساعدك تبدأ الطلب من هنا.':
        'You can ask for a return from the order page within 14 days of '
        'delivery, and I can start that for you from here.',
    'لتغيير عنوان التوصيل لطلب لم يُسلَّم بعد، أرسل لي رقم الطلب والعنوان الجديد وهعدله فورًا.':
        'To change the delivery address on an order that has not arrived yet, '
        'send me the order number and the new address and I will change it '
        'right away.',
    'عشان أغير عنوان التوصيل لطلب لسه متسلمش، ابعتلي رقم الطلب والعنوان '
            'الجديد وهعدله فورًا.':
        'To change the delivery address on an order that has not arrived yet, '
        'send me the order number and the new address and I will change it '
        'right away.',
    'شكرًا لتواصلك معنا. سيرد عليك فريق دعم ستايل هب خلال دقيقة.':
        'Thank you for reaching out. The ستايل هب support team answers within '
        'a minute.',
    'شكرًا لتواصلك معانا يا فندم. فريق دعم ستايل هب هيرد عليك خلال دقيقة.':
        'Thank you for reaching out. The ستايل هب support team answers within '
        'a minute.',
    'أهلًا يا يوسف، معك ريهام من دعم ستايل هب. كيف أساعدك اليوم؟':
        'Hi يوسف, this is ريهام from ستايل هب support. What can I help you '
        'with today?',
    'أهلاً يا يوسف، معاك ريهام من دعم ستايل هب. أقدر أساعدك في إيه النهاردة؟':
        'Hi يوسف, this is ريهام from ستايل هب support. What can I help you '
        'with today?',
    'لحظة واحدة أشيك ليك... شحنتك وصلت مركز توزيع القاهرة ومتوقع تطلع للتوصيل '
            'بكرة الصبح إن شاء الله.':
        'One moment while I check... your shipment reached the Cairo '
        'distribution centre and should go out for delivery tomorrow '
        'morning.',
    // The home promo banner. The server composes it, so it is the platform's
    // own words and reads English in an English app.
    'خصم ٢٥٪ على أول حجز': '25% off your first booking',
    // The same banner once the digits are Latin: the server text reaches the
    // dictionary after the app normalises them.
    'خصم 25% على أول حجز': '25% off your first booking',
    'خصم 25٪ على أول حجز': '25% off your first booking',
    'خصم ٢٥% على أول حجز': '25% off your first booking',
    'للعملاء الجدد — على كل الخدمات': 'For new customers — on every service',
    // The demo banner the previews draw, worded slightly differently.
    'للعملاء الجداد — على كل خدمات العناية والسبا':
        'For new customers — on every care and spa service',
    'احجز الآن': 'Book now',
    // The clinic's specialty chips: the platform catalogue's values, not the
    // business's own words. A chip is exactly one of these.
    'حلاقة': 'Barber',
    'أسنان': 'Dentist',
    'سبا': 'Spa',
    'تدريب': 'Training',
    // The platform's notes on a booking.
    'أُلغي قبل الموعد بيوم': 'Canceled a day before',
    'اتلغى قبل الموعد بيوم': 'Canceled a day before',
    'تم إلغاء الحجز': 'Booking canceled',
  };

  /// Rows the platform builds from a template: an order number, a rating, a
  /// redeemed discount.
  static final List<(RegExp, String Function(Match))> _patterns = [
    (RegExp(r'^تقييم طلب #'), (m) => 'Rated order #'),
    (RegExp(r'^طلب #'), (m) => 'Order #'),
    (
      RegExp(r'^استبدال: خصم (\S+) ج\.م$'),
      (m) => 'Redeemed: ${m[1]} EGP discount',
    ),
    (RegExp(r'(\d+)\s*٪'), (m) => '${m[1]}%'),
    (
      RegExp(r'^التوصيل خلال (.+)$'),
      (m) => 'Delivery within ${m[1]}',
    ),
    // «قيمته ★★★★★»: the platform's note that the customer rated a visit.
    (RegExp(r'^قيمته (.*)$'), (m) => 'You rated it ${m[1]}'),
  ];

  static final _clock = RegExp(r'(\d{1,2}:\d{2})\s*([صم])');

  /// Longest first: "التوصيل المتوقع" has to win before "التوصيل".
  static const Map<String, String> _phrases = {
    // The platform's delivery wording.
    'التوصيل المتوقع': 'Expected delivery',
    'صالح حتى': 'Valid until',
    'صالح لمدة': 'Valid for',
    'انتهى في': 'Expired on',
    'نهاية الأسبوع': 'the end of the week',
    'أيام عمل': 'working days',
    'أيام': 'days',
    'يوم': 'day',
    'أقرب موعد': 'Next available',
    'أقرب ميعاد': 'Next available',
    'العضوية البلاتينية': 'Platinum membership',
    'العضوية الذهبية': 'Gold membership',
    'العضوية البرونزية': 'Bronze membership',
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
