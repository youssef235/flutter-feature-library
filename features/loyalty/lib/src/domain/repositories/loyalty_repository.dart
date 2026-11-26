import '../entities/loyalty_account.dart';

/// The wallet bundle the loyalty screen renders in one pass.
final class LoyaltyOverview {
  const LoyaltyOverview({
    required this.account,
    required this.rewards,
    required this.history,
  });

  final LoyaltyAccount account;
  final List<LoyaltyReward> rewards;
  final List<LoyaltyHistoryEntry> history;
}

/// Per-user loyalty persistence.
abstract interface class LoyaltyRepository {
  Future<LoyaltyOverview> overview(String userId);

  /// Redeems a reward, one shot. Throws [LoyaltyException] for unknown,
  /// locked or unaffordable rewards.
  Future<LoyaltyOverview> redeem(String userId, String rewardId);
}

/// Domain failure for the loyalty feature; [message] is user-presentable.
final class LoyaltyException implements Exception {
  const LoyaltyException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'LoyaltyException($code): $message';
}
