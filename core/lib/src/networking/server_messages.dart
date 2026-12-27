import 'dart:developer' as developer;

/// Arabic copy for the server's machine codes.
///
/// A code the platform knows gets its own sentence. Anything else falls back to
/// the app's generic line, so an English server message never reaches a
/// customer's screen: the backend answers with its own English text for some
/// failures ("This service does not exist"), and that text used to be shown
/// as it arrived.
const Map<String, String> serverErrorMessages = {
  'SERVICE_NOT_FOUND': 'الخدمة دي مش متاحة للحجز دلوقتي. جرّب خدمة تانية.',
  'SPECIALIST_NOT_FOUND': 'الأخصائي ده مش متاح دلوقتي.',
  'SLOT_TAKEN': 'هذا الموعد محجوز من قبل. اختار ميعاد تاني.',
  'BOOKING_NOT_FOUND': 'هذا الحجز غير موجود.',
  'INTENT_NOT_FOUND': 'عملية الدفع مش موجودة. ابدأ الحجز من الأول.',
  'AMOUNT_INVALID': 'المبلغ غير صحيح.',
  'CURRENCY_INVALID': 'العملة غير صحيحة.',
  'DESCRIPTION_TOO_LONG': 'الوصف أطول من المسموح.',
  // The server gates every admin route by the app's features (the old
  // NOT_APP_FAMILY answer is gone), so this is the line an owner meets when he
  // opens a page his app does not carry. It has to say what to do about it.
  'FEATURE_NOT_ENABLED': 'الميزة دي مش مفعّلة على التطبيق ده. فعّلها من إعدادات التطبيق.',
  'NOT_FOUND': 'الحاجة دي مش موجودة.',
  'FORBIDDEN': 'مش مسموح لك بالإجراء ده.',
  'VALIDATION_FAILED': 'في بيانات ناقصة أو غير صحيحة.',
  'PAYMENT_UNAVAILABLE': 'خدمة الدفع مش متاحة دلوقتي.',
  // A sign-in that failed is the person's own input, never a broken server:
  // without these, a mistyped password read as «حصل خطأ من السيرفر» and sent
  // the owner looking for a fault that was not there.
  'INVALID_CREDENTIALS': 'الإيميل أو الباسورد غلط. جرّب تاني.',
  'EMAIL_TAKEN': 'الإيميل ده متسجل قبل كده. جرّب إيميل تاني.',
  'UNAUTHORIZED': 'الجلسة انتهت. سجّل دخول تاني.',
  'TOKEN_EXPIRED': 'الجلسة انتهت. سجّل دخول تاني.',
  'WRONG_TOKEN_TYPE': 'الجلسة دي مش صالحة للتطبيق. سجّل دخول تاني.',
  // Google sign-in failures carry one code from the server. It used to fall
  // back to «حصل خطأ من السيرفر», which told the person nothing they could
  // act on: the two real causes are a token the server would not take and an
  // address already tied to another Google account.
  'INVALID_GOOGLE_TOKEN':
      'دخول Google ماقدرش يكمل. لو الإيميل ده مربوط بحساب Google تاني، سجّل دخول بالإيميل والباسورد.',
};

/// The line shown when the server fails without a code the app knows.
const String genericServerMessage = 'حصل خطأ من السيرفر. جرّب مرة تانية.';

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

/// The sentence a customer may see for a failed request.
///
/// The server's own text wins only when it is already Arabic (the backend
/// writes Arabic for some codes); otherwise the machine code decides, and an
/// unknown code gets the generic line.
String arabicErrorMessage(String? code, String? raw) {
  if (raw != null && _arabic.hasMatch(raw)) return raw;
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
