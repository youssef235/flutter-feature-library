part of 'loyalty_cubit.dart';

enum LoyaltyStatus { loading, ready, submitting, failure }

/// Immutable view model for the loyalty screen.
final class LoyaltyState {
  const LoyaltyState({
    this.status = LoyaltyStatus.loading,
    this.account,
    this.rewards = const [],
    this.history = const [],
    this.errorMessage,
  });

  final LoyaltyStatus status;
  final LoyaltyAccount? account;
  final List<LoyaltyReward> rewards;
  final List<LoyaltyHistoryEntry> history;
  final String? errorMessage;

  LoyaltyState copyWith({
    LoyaltyStatus? status,
    LoyaltyAccount? account,
    List<LoyaltyReward>? rewards,
    List<LoyaltyHistoryEntry>? history,
    String? Function()? errorMessage,
  }) =>
      LoyaltyState(
        status: status ?? this.status,
        account: account ?? this.account,
        rewards: rewards ?? this.rewards,
        history: history ?? this.history,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
