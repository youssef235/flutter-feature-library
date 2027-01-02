import 'package:app_core/app_core.dart';

/// The words the loyalty screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class LoyaltyStrings {
  const LoyaltyStrings({
    this.isArabic = true,
    required this.title,
    required this.availablePoints,
    required this.redeemHeading,
    required this.historyHeading,
    required this.pointsToNextTpl,
    required this.tierProgressTpl,
    required this.locked,
    required this.costTpl,
    required this.redeemTitle,
    required this.redeemBodyTpl,
    required this.cancel,
    required this.redeem,
    required this.notFound,
    required this.rewardLocked,
    required this.insufficientPoints,
  });

  final String title;
  final String availablePoints;
  final String redeemHeading;
  final String historyHeading;
  final String pointsToNextTpl;
  final String tierProgressTpl;
  final String locked;
  final String costTpl;
  final String redeemTitle;
  final String redeemBodyTpl;
  final String cancel;
  final String redeem;
  final String notFound;

  /// A reward the customer has not unlocked yet.
  final String rewardLocked;

  /// Not enough points for the reward they picked.
  final String insufficientPoints;

  /// Whether these words are Arabic; the digits follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static LoyaltyStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// A count in the app's own digits.
  String count(num value) => AppMoney.digits('$value');

  String pointsToNext(String n, String tier) => AppMoney.oneCount(
    pointsToNextTpl.replaceAll('{n}', n).replaceAll('{tier}', tierName(tier)),
  );

  String tierProgress(String percent) =>
      tierProgressTpl.replaceAll('{p}', percent);

  String cost(String n) => AppMoney.oneCount(costTpl.replaceAll('{n}', n));

  String redeemBody(String n, String title) => redeemBodyTpl
      .replaceAll('{n}', n)
      .replaceAll('{title}', Bidi.isolateIfForeign(title));

  /// The tier's own name. The stored label carries the word «العضوية » in
  /// front of it, which the line does not want; a name that does not carry it
  /// is used as it is.
  String tierName(String label) {
    if (!AppMoney.language.isArabic) {
      // "Gold membership" answers the chip; a line that reads "the {tier}
      // tier" wants the name alone.
      return PlatformText.of(label).replaceAll(' membership', '');
    }
    const prefix = 'العضوية ';
    return label.startsWith(prefix) ? label.substring(prefix.length) : label;
  }

  static const LoyaltyStrings ar = LoyaltyStrings(
    title: 'نقاط الولاء',
    availablePoints: 'نقطة متاحة',
    redeemHeading: 'استبدل نقاطك',
    historyHeading: 'آخر الحركات',
    pointsToNextTpl: 'باقي {n} نقطة للمستوى {tier}',
    tierProgressTpl: 'تقدّمك للمستوى {p}٪',
    locked: 'مقفلة',
    costTpl: '{n} نقطة',
    redeemTitle: 'استبدال النقاط',
    redeemBodyTpl: 'سيُخصم {n} نقطة مقابل "{title}". هل أنت متأكد؟',
    cancel: 'إلغاء',
    redeem: 'استبدال',
    notFound: 'هذه المكافأة غير موجودة',
    rewardLocked: 'هذه المكافأة ما زالت مقفلة',
    insufficientPoints: 'نقاطك غير كافية لهذه المكافأة',
  );

  static const LoyaltyStrings en = LoyaltyStrings(
    isArabic: false,
    title: 'Loyalty points',
    availablePoints: 'points available',
    redeemHeading: 'Redeem your points',
    historyHeading: 'Recent activity',
    pointsToNextTpl: '{n} points to the {tier} tier',
    tierProgressTpl: 'Your progress to that tier: {p}%',
    locked: 'Locked',
    costTpl: '{n} points',
    redeemTitle: 'Redeem points',
    redeemBodyTpl: 'This takes {n} points for "{title}". Are you sure?',
    cancel: 'Cancel',
    redeem: 'Redeem',
    notFound: 'That reward is not there',
    rewardLocked: 'That reward is still locked',
    insufficientPoints: 'You do not have enough points for that reward',
  );
}
