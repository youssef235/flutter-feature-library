import 'package:app_core/app_core.dart';

/// The words the store support chat draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said, down to the «ص/م» after a clock. The
/// pattern is the one `features/store_catalog` established: one class, `ar` and
/// `en`, and a getter that reads [AppMoney.language].
final class StoreSupportStrings {
  const StoreSupportStrings({
    this.isArabic = true,
    required this.title,
    required this.error,
    required this.emptyMessage,
    required this.today,
    required this.hint,
    required this.send,
    required this.agentInitial,
    required this.agentName,
    required this.agentPresence,
    required this.morningSuffix,
    required this.eveningSuffix,
    required this.replyTrack,
    required this.replyReturn,
    required this.replyPayment,
    required this.replyAddress,
  });

  final String title;
  final String error;
  final String emptyMessage;
  final String today;
  final String hint;
  final String send;
  final String agentInitial;
  final String agentName;
  final String agentPresence;
  final String morningSuffix;
  final String eveningSuffix;
  final String replyTrack;
  final String replyReturn;
  final String replyPayment;
  final String replyAddress;

  /// Whether these words are Arabic; the digits and the clock follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static StoreSupportStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// The quick-reply chips. The chip a message stores keeps its own word; this
  /// only changes the word on screen.
  String quickReply(String stored) => switch (stored) {
    'تتبع طلبي' => replyTrack,
    'إرجاع منتج' => replyReturn,
    'مشكلة في الدفع' => replyPayment,
    'تغيير العنوان' => replyAddress,
    _ => stored,
  };

  /// ٧:٠٢ م / 7:02 PM.
  String clock(DateTime at) {
    final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final minute = at.minute.toString().padLeft(2, '0');
    final suffix = at.hour < 12 ? morningSuffix : eveningSuffix;
    return '${AppMoney.digits('$hour12:$minute')} $suffix';
  }

  static const StoreSupportStrings ar = StoreSupportStrings(
    title: 'الدعم الفني',
    error: 'حصل خطأ',
    emptyMessage: 'اكتب رسالتك الأول',
    today: 'النهاردة',
    hint: 'اكتب رسالتك...',
    send: 'إرسال',
    agentInitial: 'ر',
    agentName: 'ريهام — فريق الدعم',
    agentPresence: 'متاحة الآن — بترد في دقايق',
    morningSuffix: 'ص',
    eveningSuffix: 'م',
    replyTrack: 'تتبع طلبي',
    replyReturn: 'إرجاع منتج',
    replyPayment: 'مشكلة في الدفع',
    replyAddress: 'تغيير العنوان',
  );

  static const StoreSupportStrings en = StoreSupportStrings(
    isArabic: false,
    title: 'Support',
    error: 'Something went wrong',
    emptyMessage: 'Write your message first',
    today: 'Today',
    hint: 'Write your message...',
    send: 'Send',
    agentInitial: 'R',
    agentName: 'Reham — the support team',
    agentPresence: 'Online now — replies in minutes',
    morningSuffix: 'AM',
    eveningSuffix: 'PM',
    replyTrack: 'Track my order',
    replyReturn: 'Return a product',
    replyPayment: 'A payment problem',
    replyAddress: 'Change the address',
  );
}
