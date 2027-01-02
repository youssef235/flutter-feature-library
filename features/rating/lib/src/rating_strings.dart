import 'package:app_core/app_core.dart';

/// The words the rating screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class RatingStrings {
  const RatingStrings({
    this.isArabic = true,
    required this.title,
    required this.skip,
    required this.submit,
    required this.noOrderTitle,
    required this.noOrderBody,
    required this.thanks,
    required this.questionTpl,
    required this.orderLineTpl,
    required this.noteHint,
    required this.courierTitle,
    required this.courierNameTpl,
    required this.courierDeliveredTpl,
    required this.tipTitle,
    required this.otherAmount,
    required this.tagFresh,
    required this.tagHot,
    required this.tagPackaging,
    required this.tagPortion,
    required this.tagSauce,
    required this.alreadyRated,
  });

  /// A failure the screen words itself.
  final String alreadyRated;

  final String title;
  final String skip;
  final String submit;
  final String noOrderTitle;
  final String noOrderBody;
  final String thanks;
  final String questionTpl;
  final String orderLineTpl;
  final String noteHint;
  final String courierTitle;
  final String courierNameTpl;
  final String courierDeliveredTpl;
  final String tipTitle;
  final String otherAmount;
  final String tagFresh;
  final String tagHot;
  final String tagPackaging;
  final String tagPortion;
  final String tagSauce;

  /// Whether these words are Arabic; the counters follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static RatingStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String question(String name) =>
      questionTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  String orderLine(String number, String delivered) => orderLineTpl
      .replaceAll('{number}', number)
      .replaceAll('{delivered}', delivered);

  String courierName(String name) =>
      courierNameTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  /// «وصّل طلبك في ٢٥ دقيقة» / «Delivered your order in 25 minutes».
  String courierDelivered(int minutes) =>
      courierDeliveredTpl.replaceAll('{minutes}', AppMoney.digits('$minutes'));

  /// A star's name for a screen reader: «٥ نجوم» / «5 stars».
  String starLabel(int star) => isArabic
      ? 'نجمة ${AppMoney.digits('$star')}'
      : (star == 1 ? '1 star' : '$star stars');

  /// The quick-tag chips. The tag a rating stores keeps its own word; this
  /// only changes the word on screen.
  String tag(String stored) => switch (stored) {
    'الأكل طازج' => tagFresh,
    'وصل ساخن' => tagHot,
    'التغليف ممتاز' => tagPackaging,
    'الكمية كافية' => tagPortion,
    'الصوص حلو' => tagSauce,
    _ => stored,
  };

  static const RatingStrings ar = RatingStrings(
    title: 'تقييم الطلب',
    skip: 'تخطي',
    submit: 'إرسال التقييم',
    noOrderTitle: 'لا يوجد طلب مختار للتقييم',
    noOrderBody: 'افتح التقييم من طلب مستلَم لتقييمه.',
    thanks: 'شكرًا على تقييمك!',
    questionTpl: 'عجبك الطلب من {name}؟',
    orderLineTpl: 'طلب {number} — {delivered}',
    noteHint: 'اكتب ملاحظتك (اختياري)...',
    courierTitle: 'تقييم الطيار',
    courierNameTpl: 'م {name}',
    courierDeliveredTpl: 'وصّل طلبك في {minutes} دقيقة',
    tipTitle: 'إكرامية للطيار (اختياري)',
    otherAmount: 'مبلغ آخر',
    tagFresh: 'الأكل طازج',
    tagHot: 'وصل ساخن',
    tagPackaging: 'التغليف ممتاز',
    tagPortion: 'الكمية كافية',
    tagSauce: 'الصوص حلو',
    alreadyRated: 'قيّمت هذا الطلب من قبل.',
  );

  static const RatingStrings en = RatingStrings(
    isArabic: false,
    title: 'Rate the order',
    skip: 'Skip',
    submit: 'Send the rating',
    noOrderTitle: 'No order picked to rate',
    noOrderBody: 'Open the rating from a delivered order to rate it.',
    thanks: 'Thanks for your rating!',
    questionTpl: 'Did you like the order from {name}?',
    orderLineTpl: 'Order {number} — {delivered}',
    noteHint: 'Write your note (optional)...',
    courierTitle: 'Rate the courier',
    courierNameTpl: 'Courier {name}',
    courierDeliveredTpl: 'Delivered your order in {minutes} minutes',
    tipTitle: 'Tip the courier (optional)',
    otherAmount: 'Another amount',
    tagFresh: 'The food was fresh',
    tagHot: 'It arrived hot',
    tagPackaging: 'The packaging was great',
    tagPortion: 'The portion was enough',
    tagSauce: 'The sauce was good',
    alreadyRated: 'You already rated this order.',
  );
}
