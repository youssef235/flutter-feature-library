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
