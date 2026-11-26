import 'package:app_core/app_core.dart';

/// Emitted when the user redeems a reward and the server confirms. The
/// host may forward it to checkout; the loyalty feature never imports
/// orders or coupons.
final class LoyaltyRewardRedeemed extends AppEvent {
  const LoyaltyRewardRedeemed({
    required this.rewardId,
    required this.title,
    required this.pointsSpent,
  });

  final String rewardId;
  final String title;
  final int pointsSpent;
}
