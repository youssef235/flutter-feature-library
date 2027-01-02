import 'package:app_core/app_core.dart';

/// The words the booking-rating screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BookingRatingStrings {
  const BookingRatingStrings({
    this.isArabic = true,
    required this.title,
    required this.empty,
    required this.backToBookings,
    required this.thanks,
    required this.commentHint,
    required this.tipQuestion,
    required this.noTip,
    required this.submit,
    required this.skip,
    required this.yourRating,
    required this.ownerReply,
    required this.noReply,
    required this.starsRequired,
    required this.tagCleanliness,
    required this.tagOnTime,
    required this.tagPrice,
    required this.tagService,
    required this.tagStory,
    required this.alreadyReviewed,
  });

  /// A failure the screen words itself.
  final String alreadyReviewed;

  /// Whether these words are Arabic; the counters follow them.
  final bool isArabic;

  final String title;
  final String empty;
  final String backToBookings;
  final String thanks;
  final String commentHint;
  final String tipQuestion;
  final String noTip;
  final String submit;
  final String skip;
  final String yourRating;
  final String ownerReply;
  final String noReply;
  final String starsRequired;
  final String tagCleanliness;
  final String tagOnTime;
  final String tagPrice;
  final String tagService;
  final String tagStory;

  /// The strings for the app's own language.
  static BookingRatingStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// The word for one star count, for a screen reader: «١ نجوم»…«٥ نجوم».
  String starLabel(int n) =>
      isArabic ? '${_arabicCount(n)} نجوم' : (n == 1 ? '1 star' : '$n stars');

  /// «٣ من ٥» / «3 of 5».
  String ofFive(int n) => isArabic ? '${_arabicCount(n)} من ٥' : '$n of 5';

  /// A tip amount's word: a number, or «لا» / «No» for none.
  String tip(int amount) => amount == 0 ? noTip : AppMoney.price(amount);

  /// The five criteria chips. The chip a review stores keeps its own word; this
  /// only changes the word on screen.
  String tag(String stored) => switch (stored) {
    'النضافة' => tagCleanliness,
    'الدقة في الميعاد' => tagOnTime,
    'السعر' => tagPrice,
    'المعاملة' => tagService,
    'جودة القصة' => tagStory,
    _ => stored,
  };

  static String _arabicCount(int n) => switch (n) {
    1 => '١',
    2 => '٢',
    3 => '٣',
    4 => '٤',
    _ => '٥',
  };

  static const BookingRatingStrings ar = BookingRatingStrings(
    title: 'تقييم الحجز',
    empty: 'اختر حجزًا سابقًا من حجوزاتي لتقييمه',
    backToBookings: 'رجوع لحجوزاتي',
    thanks: 'شكراً على تقييمك',
    commentHint: 'ضيف تعليقك (اختياري)...',
    tipQuestion: 'هل تريد ترك بقشيش؟',
    noTip: 'لا',
    submit: 'إرسال التقييم',
    skip: 'تخطَّ الآن',
    yourRating: 'تقييمك',
    ownerReply: 'رد صاحب النشاط',
    noReply: 'لم يردّ على تقييمك بعد. عندما يرد ستجده هنا.',
    starsRequired: 'اختر عدد النجوم أولًا',
    tagCleanliness: 'النضافة',
    tagOnTime: 'الدقة في الميعاد',
    tagPrice: 'السعر',
    tagService: 'المعاملة',
    tagStory: 'جودة القصة',
    alreadyReviewed: 'قيّمت هذا الحجز من قبل',
  );

  static const BookingRatingStrings en = BookingRatingStrings(
    isArabic: false,
    title: 'Rate the booking',
    empty: 'Pick a past booking from my bookings to rate it',
    backToBookings: 'Back to my bookings',
    thanks: 'Thanks for your rating',
    commentHint: 'Add your comment (optional)...',
    tipQuestion: 'Leave a tip?',
    noTip: 'No',
    submit: 'Send the rating',
    skip: 'Skip for now',
    yourRating: 'Your rating',
    ownerReply: 'Reply from the business owner',
    noReply: 'No reply yet. When the owner answers, you will find it here.',
    starsRequired: 'Pick a star count first',
    tagCleanliness: 'Cleanliness',
    tagOnTime: 'On time',
    tagPrice: 'Price',
    tagService: 'Service',
    tagStory: 'The story',
    alreadyReviewed: 'You already reviewed this booking.',
  );
}
