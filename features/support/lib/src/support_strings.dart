import 'package:app_core/app_core.dart';

/// The words the support chat draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this chat used to answer in
/// Arabic whatever that choice said, down to the «ص/م» after a clock. The
/// pattern is the one `features/store_catalog` established: one class, `ar` and
/// `en`, and a getter that reads [AppMoney.language].
final class SupportStrings {
  const SupportStrings({
    this.isArabic = true,
    required this.error,
    required this.emptyMessage,
    required this.today,
    required this.hint,
    required this.send,
    required this.supportFallback,
    required this.supportWithNameTpl,
    required this.presence,
    required this.morningSuffix,
    required this.eveningSuffix,
    required this.replyWhere,
    required this.replyPayment,
    required this.replyEdit,
    required this.replyCancel,
  });

  final String error;
  final String emptyMessage;
  final String today;
  final String hint;
  final String send;
  final String supportFallback;
  final String supportWithNameTpl;
  final String presence;
  final String morningSuffix;
  final String eveningSuffix;
  final String replyWhere;
  final String replyPayment;
  final String replyEdit;
  final String replyCancel;

  /// Whether these words are Arabic; the digits and the clock follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static SupportStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// «دعم مطعم الشرق» / «Sharq support»; «الدعم» / «Support» when the host has
  /// no name yet.
  String supportName(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty
        ? supportFallback
        : supportWithNameTpl.replaceAll('{name}', trimmed);
  }

  /// The quick-reply chips. The chip a message stores keeps its own word; this
  /// only changes the word on screen.
  String quickReply(String stored) => switch (stored) {
    'وين طلبي؟' => replyWhere,
    'مشكلة في الدفع' => replyPayment,
    'تعديل الطلب' => replyEdit,
    'إلغاء' => replyCancel,
    _ => stored,
  };

  /// ٧:٠٢ م / 7:02 PM.
  String clock(DateTime at) {
    final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final minute = at.minute.toString().padLeft(2, '0');
    final suffix = at.hour < 12 ? morningSuffix : eveningSuffix;
    return '${AppMoney.digits('$hour12:$minute')} $suffix';
  }

  static const SupportStrings ar = SupportStrings(
    error: 'حصل خطأ',
    emptyMessage: 'اكتب رسالتك الأول',
    today: 'اليوم',
    hint: 'اكتب رسالتك...',
    send: 'إرسال',
    supportFallback: 'الدعم',
    supportWithNameTpl: 'دعم {name}',
    presence: 'متصل الآن — بيرد خلال دقيقة',
    morningSuffix: 'ص',
    eveningSuffix: 'م',
    replyWhere: 'وين طلبي؟',
    replyPayment: 'مشكلة في الدفع',
    replyEdit: 'تعديل الطلب',
    replyCancel: 'إلغاء',
  );

  static const SupportStrings en = SupportStrings(
    isArabic: false,
    error: 'Something went wrong',
    emptyMessage: 'Write your message first',
    today: 'Today',
    hint: 'Write your message...',
    send: 'Send',
    supportFallback: 'Support',
    supportWithNameTpl: '{name} support',
    presence: 'Online now — replies in a minute',
    morningSuffix: 'AM',
    eveningSuffix: 'PM',
    replyWhere: 'Where is my order?',
    replyPayment: 'A payment problem',
    replyEdit: 'Change the order',
    replyCancel: 'Cancel it',
  );
}
