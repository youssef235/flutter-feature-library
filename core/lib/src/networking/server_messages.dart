import 'dart:developer' as developer;

/// Arabic copy for the server's machine codes.
///
/// A code the platform knows gets its own sentence. Anything else falls back to
/// the app's generic line, so an English server message never reaches a
/// customer's screen: the backend answers with its own English text for some
/// failures ("This service does not exist"), and that text used to be shown
/// as it arrived.
const Map<String, String> serverErrorMessages = {
  'SERVICE_NOT_FOUND': 'هذه الخدمة غير متاحة للحجز الآن. جرّب خدمة أخرى.',
  'SPECIALIST_NOT_FOUND': 'هذا الأخصائي غير متاح الآن.',
  'SLOT_TAKEN': 'هذا الموعد محجوز من قبل. اختر موعدًا آخر.',
  'BOOKING_NOT_FOUND': 'هذا الحجز غير موجود.',
  'INTENT_NOT_FOUND': 'عملية الدفع غير موجودة. ابدأ الحجز من جديد.',
  'AMOUNT_INVALID': 'المبلغ غير صحيح.',
  'CURRENCY_INVALID': 'العملة غير صحيحة.',
  'DESCRIPTION_TOO_LONG': 'الوصف أطول من المسموح.',
  // The server gates every admin route by the app's features (the old
  // NOT_APP_FAMILY answer is gone), so this is the line an owner meets when he
  // opens a page his app does not carry. It has to say what to do about it.
  'FEATURE_NOT_ENABLED':
      'هذه الميزة غير مفعّلة على هذا التطبيق. فعّلها من إعدادات التطبيق.',
  'NOT_FOUND': 'هذا العنصر غير موجود.',
  'FORBIDDEN': 'غير مسموح لك بهذا الإجراء.',
  'VALIDATION_FAILED': 'هناك بيانات ناقصة أو غير صحيحة.',
  'PAYMENT_UNAVAILABLE': 'خدمة الدفع غير متاحة الآن.',
  // A rejected request body: the server names the field in English, so the
  // code is what a customer can read. It used to fall back to the generic
  // line, which said nothing about what to fix.
  'VALIDATION_ERROR': 'البيانات غير صحيحة. راجع الحقول المطلوبة.',
  // A sign-in that failed is the person's own input, never a broken server:
  // without these, a mistyped password read as a server fault and sent the
  // owner looking for a fault that was not there.
  'INVALID_CREDENTIALS': 'البريد الإلكتروني أو كلمة المرور غير صحيحة. جرّب مرة أخرى.',
  'EMAIL_TAKEN': 'هذا البريد مسجل من قبل. جرّب بريدًا آخر.',
  'PHONE_TAKEN': 'هذا الرقم مسجل من قبل. جرّب رقمًا آخر.',
  'INVALID_INPUT': 'البيانات المرسلة غير صحيحة. راجعها وجرّب مرة أخرى.',
  'WEAK_PASSWORD': 'كلمة المرور ضعيفة. اختر كلمة مرور أقوى.',
  'INVALID_CODE': 'الكود غير صحيح أو انتهت صلاحيته. اطلب كودًا جديدًا.',
  'TOO_MANY_REQUESTS': 'محاولات كثيرة في وقت قصير. انتظر قليلًا ثم جرّب.',
  'UNAUTHORIZED': 'انتهت الجلسة. سجّل الدخول مرة أخرى.',
  'SIGN_IN_REQUIRED': 'انتهت الجلسة. سجّل الدخول مرة أخرى.',
  'TOKEN_EXPIRED': 'انتهت الجلسة. سجّل الدخول مرة أخرى.',
  'WRONG_TOKEN_TYPE': 'هذه الجلسة غير صالحة للتطبيق. سجّل الدخول مرة أخرى.',
  // Google sign-in failures carry one code from the server. It used to fall
  // back to the generic line, which told the person nothing they could act
  // on: the two real causes are a token the server would not take and an
  // address already tied to another Google account.
  'INVALID_GOOGLE_TOKEN':
      'تعذّر إكمال الدخول عبر Google. إذا كان هذا البريد مرتبطًا بحساب Google آخر، فسجّل الدخول بالبريد وكلمة المرور.',

  // Every remaining code the server throws, so no failure falls through to a
  // line that says nothing about what went wrong. The platform's own flows
  // come first above; these are the rest of the API surface.
  'ADDRESS_NOT_FOUND': 'هذا العنوان غير موجود.',
  'ADDRESS_REQUIRED': 'عنوان التوصيل مطلوب.',
  'ALREADY_RATED': 'لقد قيّمت هذا الطلب من قبل.',
  'ALREADY_REVIEWED': 'لقد كتبت تقييمك لهذا المنتج من قبل.',
  'ALREADY_USED': 'هذا الكوبون مستخدم من قبل.',
  'API_KEY_EXISTS': 'يوجد مفتاح API بهذا الاسم.',
  'API_KEY_INVALID': 'مفتاح API غير صحيح.',
  'API_KEY_NOT_FOUND': 'مفتاح API غير موجود.',
  'APP_COLOR_INVALID': 'اللون غير صحيح. اختر لونًا بصيغة صحيحة.',
  'APP_CONFIG_TOO_LARGE': 'ملف إعداد التطبيق أكبر من المسموح.',
  'APP_DASHBOARD_COLOR_INVALID': 'لون لوحة التحكم غير صحيح.',
  'APP_DASHBOARD_LANGUAGE_INVALID': 'لغة لوحة التحكم غير مدعومة.',
  'APP_DASHBOARD_LOGO_INVALID': 'شعار لوحة التحكم غير صحيح.',
  'APP_FEATURES_INVALID': 'الميزات المختارة غير صحيحة.',
  'APP_FIREBASE_CONFIG_INVALID': 'إعداد Firebase غير صحيح.',
  'APP_ID_RESERVED': 'هذا المعرّف محجوز. اختر غيره.',
  'APP_NOT_FOUND': 'هذا التطبيق غير موجود.',
  'APP_NOT_OWNER': 'هذا التطبيق ليس لك.',
  'APP_SERVICE_FEE_INVALID': 'رسوم الخدمة غير صحيحة.',
  'APP_THEME_COLOR_INVALID': 'لون الواجهة غير صحيح.',
  'APP_THEME_MODE_INVALID': 'نمط الواجهة غير صحيح.',
  'BAD_TIMEZONE': 'المنطقة الزمنية غير صحيحة.',
  'BLUEPRINT_CONFLICT': 'هناك تعارض في مخطط التطبيق.',
  'BLUEPRINT_INVALID': 'مخطط التطبيق غير صحيح.',
  'BLUEPRINT_NOT_FOUND': 'مخطط التطبيق غير موجود.',
  'BLUEPRINT_NO_UPCASTER': 'لا يمكن ترقية مخطط التطبيق إلى الإصدار المطلوب.',
  'BLUEPRINT_REQUIRED': 'مخطط التطبيق مطلوب.',
  'BLUEPRINT_RESOLVER_INVALID': 'مرجع في مخطط التطبيق غير صحيح.',
  'BLUEPRINT_SCHEMA_TOO_NEW': 'مخطط التطبيق أحدث من الإصدار الذي يدعمه السيرفر.',
  'BLUEPRINT_TOO_LARGE': 'مخطط التطبيق أكبر من المسموح.',
  'BUILD_ALREADY_RUNNING': 'هناك بناء جارٍ بالفعل. انتظر حتى ينتهي.',
  'BUILD_ARTIFACT_MISSING': 'ملف البناء غير موجود.',
  'BUILD_LIMIT_REACHED': 'وصلت إلى الحد الأقصى للبناءات.',
  'BUILD_NOT_CONFIGURED': 'البناء غير مهيّأ على السيرفر.',
  'BUILD_NOT_FOUND': 'هذا البناء غير موجود.',
  'BUILD_NOT_READY': 'هذا البناء لم يكتمل بعد.',
  'BUILD_QUEUE_FULL': 'قائمة البناء ممتلئة الآن. جرّب بعد قليل.',
  'CART_EMPTY': 'سلتك فارغة.',
  'CATEGORY_NOT_FOUND': 'هذا القسم غير موجود.',
  'CITY_NOT_FOUND': 'هذه المدينة غير موجودة.',
  'CITY_REQUIRED': 'المدينة مطلوبة.',
  'CLOUD_BUILD_BUSY': 'خدمة البناء مشغولة الآن. جرّب بعد قليل.',
  'CLOUD_BUILD_NOT_CONFIGURED': 'خدمة البناء السحابي غير مهيّأة.',
  'COUPON_ALREADY_USED': 'هذا الكوبون مستخدم من قبل.',
  'COUPON_EXPIRED': 'هذا الكوبون منتهي.',
  'COUPON_NOT_APPLICABLE': 'هذا الكوبون لا ينطبق على طلبك.',
  'COUPON_NOT_FOUND': 'هذا الكوبون غير موجود.',
  'COUPON_NOT_USABLE': 'هذا الكوبون غير قابل للاستخدام الآن.',
  'COUPON_UNKNOWN': 'كود الخصم غير معروف.',
  'DAY_CLOSED': 'هذا اليوم مغلق للحجز.',
  'DAY_NOT_FOUND': 'هذا اليوم غير موجود.',
  'DISPATCH_FAILED': 'تعذّر إرسال البناء. جرّب مرة أخرى.',
  'ENCRYPTION_FAILED': 'تعذّر تشفير البيانات.',
  'ENGINE_REQUIRED': 'محرّك التطبيق مطلوب.',
  'ENGINE_UNKNOWN': 'محرّك التطبيق غير معروف.',
  'ENTRY_NOT_FOUND': 'هذا العنصر غير موجود في السلة.',
  'EXPORT_FAILED': 'تعذّر تصدير الملف. جرّب مرة أخرى.',
  'FEATURES_REQUIRED': 'اختر ميزة واحدة على الأقل.',
  'FEATURE_DEPENDENCY_MISSING': 'هذه الميزة تحتاج ميزة أخرى غير مختارة.',
  'GITHUB_UNAVAILABLE': 'تعذّر الوصول إلى GitHub الآن. جرّب بعد قليل.',
  'IMAGE_NOT_ALLOWED': 'لا يمكن إضافة صورة لهذا الطلب.',
  'INSUFFICIENT_POINTS': 'نقاطك غير كافية.',
  'INVALID_ABI': 'معمارية البناء غير مدعومة.',
  'INVALID_ARTIFACT': 'ملف البناء غير صحيح.',
  'INVALID_CHOICE': 'الاختيار غير صحيح.',
  'INVALID_EMAIL': 'البريد الإلكتروني غير صحيح.',
  'INVALID_FILTER': 'الفلتر غير صحيح.',
  'INVALID_MESSAGE': 'الرسالة غير صحيحة.',
  'INVALID_NAME': 'الاسم غير صحيح.',
  'INVALID_PLATFORM': 'المنصة غير مدعومة.',
  'INVALID_RATING': 'التقييم غير صحيح.',
  'INVALID_SHIPPING': 'طريقة الشحن غير صحيحة.',
  'INVALID_SORT': 'الترتيب المطلوب غير مدعوم.',
  'INVALID_STARS': 'عدد النجوم غير صحيح.',
  'INVALID_STARTS_AT': 'وقت البداية غير صحيح.',
  'INVALID_TAB': 'هذا التاب غير معروف.',
  'INVALID_TAG': 'الوسم غير صحيح.',
  'INVALID_TIP': 'قيمة البقشيش غير صحيحة.',
  'INVALID_VALUE': 'القيمة غير صحيحة.',
  'KEYSTORE_NOT_FOUND': 'ملف التوقيع غير موجود.',
  'KEYSTORE_UNREADABLE': 'ملف التوقيع غير مقروء.',
  'LOCAL_BUILD_DISABLED': 'البناء المحلي معطّل.',
  'LOCAL_BUILD_NOT_STARTED': 'لم يبدأ بناء محلي.',
  'LOCAL_BUILD_UNAVAILABLE': 'البناء المحلي غير متاح.',
  'LOCAL_BUILD_UNSUPPORTED': 'البناء المحلي غير مدعوم لهذا الطلب.',
  'MAIL_BODY_FAILED': 'تعذّر تجهيز نص البريد.',
  'MAIL_NOT_CONFIGURED': 'إرسال البريد غير مهيّأ.',
  'MAIL_REFUSED': 'رفض السيرفر إرسال البريد.',
  'MAIL_UNREACHABLE': 'تعذّر الوصول إلى سيرفر البريد.',
  'MEDIA_EMPTY': 'الملف فارغ.',
  'MEDIA_NOT_FOUND': 'هذا الملف غير موجود.',
  'MEDIA_QUOTA_BYTES': 'مساحة الملفات اكتملت.',
  'MEDIA_QUOTA_FILES': 'عدد الملفات وصل الحد الأقصى.',
  'MEDIA_TOO_LARGE': 'الملف أكبر من المسموح.',
  'MEDIA_TYPE_UNSUPPORTED': 'نوع الملف غير مدعوم.',
  'METHODS_LIMIT': 'عدد طرق الدفع وصل الحد الأقصى.',
  'METHOD_NOT_FOUND': 'طريقة الدفع غير موجودة.',
  'NOTHING_TO_SAVE': 'لا يوجد ما يُحفظ.',
  'NOT_APP_OWNER': 'هذا التطبيق ليس لك.',
  'NOT_CANCELABLE': 'لا يمكن إلغاء هذا الحجز.',
  'NOT_PURCHASED': 'هذه الميزة متاحة بعد الشراء فقط.',
  'NOT_RATED': 'لم تقيّم هذا الطلب بعد.',
  'NOT_RESCHEDULABLE': 'لا يمكن تغيير موعد هذا الحجز.',
  'NOT_REVIEWED': 'لا يوجد تقييم منشور لهذا المنتج.',
  'NO_APP_FOR_PAYMENT_SETTINGS': 'لا يوجد تطبيق لإعدادات الدفع.',
  'ORDER_NOT_CANCELABLE': 'لا يمكن إلغاء هذا الطلب.',
  'ORDER_NOT_FOUND': 'هذا الطلب غير موجود.',
  'PACKAGE_NOT_FOUND': 'هذه الباقة غير موجودة.',
  'PAYMENT_KEYS_INCOMPLETE': 'مفاتيح الدفع ناقصة.',
  'PRESCRIPTION_NOT_FOUND': 'لا توجد روشتة على هذا الطلب.',
  'PRODUCT_NOT_FOUND': 'هذا المنتج غير موجود.',
  'PROVIDER_BAD_RESPONSE': 'رد مزوّد الدفع غير مفهوم.',
  'PROVIDER_REFUSED': 'رفض مزوّد الدفع العملية.',
  'PROVIDER_UNREACHABLE': 'تعذّر الوصول إلى مزوّد الدفع.',
  'PURGE_NOT_CONFIRMED': 'لم يتم تأكيد الحذف.',
  'REFERENCE_AMBIGUOUS': 'مرجع العملية غير واضح.',
  'REFUND_NOT_FOUND': 'لا يوجد استرداد منتظر لهذا الطلب.',
  'REQUEST_NOT_FOUND': 'هذا الطلب غير موجود.',
  'RESTAURANT_NOT_FOUND': 'هذا المطعم غير موجود.',
  'REWARD_LOCKED': 'هذه المكافأة مقفلة.',
  'REWARD_NOT_FOUND': 'هذه المكافأة غير موجودة.',
  'SECRETS_DISABLED': 'إدارة الأسرار معطّلة.',
  'SECRET_NOT_FOUND': 'هذا السر غير موجود.',
  'SECRET_UNREADABLE': 'تعذّر قراءة هذا السر.',
  'SIGNING_DISABLED': 'توقيع التطبيق معطّل.',
  'SIGNING_LINK_INVALID': 'رابط التوقيع غير صحيح.',
  'SITE_BUILD_DISABLED': 'بناء الموقع معطّل.',
  'SITE_BUILD_NOT_CONFIGURED': 'بناء الموقع غير مهيّأ.',
  'SITE_BUILD_NOT_FOUND': 'هذا البناء للموقع غير موجود.',
  'SITE_BUILD_RUNNING': 'هناك بناء للموقع جارٍ الآن.',
  'SITE_DOMAIN_NOT_SET': 'لم يُضبط نطاق الموقع.',
  'SITE_DOMAIN_NOT_VERIFIED': 'نطاق الموقع غير موثّق.',
  'SITE_KEY_NOT_FOUND': 'مفتاح الموقع غير موجود.',
  'SITE_MANIFEST_INCOMPLETE': 'ملف الموقع ناقص.',
  'SLOT_NOT_FOUND': 'هذا الموعد غير موجود.',
  'SOURCE_NOT_AVAILABLE': 'المصدر المطلوب غير متاح.',
  'TEMPLATE_NOT_BUILDABLE': 'هذا القالب لا يمكن بناؤه.',
  'UNKNOWN_CITY': 'هذه المدينة غير معروفة.',
  'VALUE_TOO_LARGE': 'القيمة أكبر من المسموح.',
  'VENUE_NOT_FOUND': 'هذا المكان غير موجود.',
  'WEBHOOK_INVALID': 'إشعار الدفع غير صحيح.',
  'WEBHOOK_SIGNATURE_INVALID': 'توقيع إشعار الدفع غير صحيح.',
  'WEBHOOK_STATUS_INVALID': 'حالة إشعار الدفع غير صحيحة.',
};

/// What a field is called on screen, so a rejected body reads
/// «الاسم الكامل مطلوب» and not the server's English field name.
const Map<String, String> fieldLabels = {
  'displayName': 'الاسم الكامل',
  'fullName': 'الاسم الكامل',
  'name': 'الاسم',
  'email': 'البريد الإلكتروني',
  'password': 'كلمة المرور',
  'newPassword': 'كلمة المرور',
  'phone': 'رقم الهاتف',
  'code': 'الكود',
  'orderId': 'رقم الطلب',
  'title': 'العنوان',
  'description': 'الوصف',
  'amount': 'المبلغ',
  'city': 'المدينة',
  'address': 'العنوان',
  'rating': 'التقييم',
};

/// Fields whose Arabic name is feminine, so the sentence agrees with it:
/// «كلمة المرور مطلوبة», not «مطلوب».
const Set<String> feminineFields = {'password', 'newPassword', 'city'};

/// A rejected body, written from the fields that failed: the server names
/// them in English, so the field label and the kind decide the sentence.
/// Returns null when the body named no field the app can label.
String? validationMessage(List<Object?>? violations) {
  if (violations == null || violations.isEmpty) return null;
  final said = <String>{};
  for (final raw in violations) {
    if (raw is! Map) continue;
    final field = raw['field'];
    final kind = raw['kind'];
    if (field is! String) continue;
    final label = fieldLabels[field] ?? field;
    final feminine = feminineFields.contains(field);
    said.add(kind == 'REQUIRED'
        ? '$label ${feminine ? 'مطلوبة' : 'مطلوب'}.'
        : '$label ${feminine ? 'غير صحيحة' : 'غير صحيح'}.');
  }
  return said.isEmpty ? null : said.join(' ');
}

/// The line shown when the server fails without a code the app knows.
const String genericServerMessage = 'حدث خطأ من السيرفر. جرّب مرة أخرى.';

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

/// The sentence a customer may see for a failed request.
///
/// The server's own text wins only when it is already Arabic (the backend
/// writes Arabic for some codes); otherwise the machine code decides, and an
/// unknown code gets the generic line.
String arabicErrorMessage(String? code, String? raw,
    {List<Object?>? violations}) {
  if (raw != null && _arabic.hasMatch(raw)) return raw;
  final byField = validationMessage(violations);
  if (byField != null) return byField;
  final known = code == null ? null : serverErrorMessages[code];
  return known ?? genericServerMessage;
}

/// Keeps the server's own words, with its code and status, in the log.
///
/// The screen shows Arabic, so this is the only place the English explanation
/// survives: without it the reason a request failed is gone.
void logServerError({int? status, String? code, String? raw}) {
  developer.log(
    'api ${status ?? '-'} ${code ?? '-'}: ${raw ?? '-'}',
    name: 'banna.api',
  );
}
