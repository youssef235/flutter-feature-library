import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/loyalty_account.dart';
import '../../domain/repositories/loyalty_repository.dart';
import '../../loyalty_events.dart';
import '../../loyalty_strings.dart';

part 'loyalty_state.dart';

/// Coordinates the loyalty wallet (design ro3): load balance, tier,
/// rewards and history, and redeem rewards. Pure UI + events (rule 12):
/// the cubit never knows about checkout.
final class LoyaltyCubit extends Cubit<LoyaltyState> {
  LoyaltyCubit({
    required LoyaltyRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const LoyaltyState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(LoyaltyException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = LoyaltyStrings.forAppLanguage;
    return switch (e.code) {
      'not_found' => s.notFound,
      'locked' => s.rewardLocked,
      'insufficient' => s.insufficientPoints,
      _ => e.message,
    };
  }


  final LoyaltyRepository _repository;
  final EventBus _eventBus;
  String? _userId;

  String? get userId => _userId;

  Future<void> loadFor(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: LoyaltyStatus.loading));
    await _reload();
  }

  Future<void> _reload() async {
    try {
      final overview = await _repository.overview(_requireUser());
      emit(
        LoyaltyState(
          status: LoyaltyStatus.ready,
          account: overview.account,
          rewards: overview.rewards,
          history: overview.history,
        ),
      );
    } on LoyaltyException catch (e) {
      emit(
        state.copyWith(
          status: LoyaltyStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Redeems a reward. Returns false with a failure state when the server
  /// refuses (unknown / locked / insufficient points).
  Future<bool> redeem(String rewardId) async {
    emit(state.copyWith(status: LoyaltyStatus.submitting));
    try {
      final overview = await _repository.redeem(_requireUser(), rewardId);
      emit(
        LoyaltyState(
          status: LoyaltyStatus.ready,
          account: overview.account,
          rewards: overview.rewards,
          history: overview.history,
        ),
      );
      final reward = overview.rewards
          .where((r) => r.id == rewardId)
          .firstOrNull;
      _eventBus.emit(
        LoyaltyRewardRedeemed(
          rewardId: rewardId,
          title: reward?.title ?? rewardId,
          pointsSpent: reward?.cost ?? 0,
        ),
      );
      return true;
    } on LoyaltyException catch (e) {
      emit(
        state.copyWith(
          status: LoyaltyStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
      return false;
    }
  }

  String _requireUser() {
    final userId = _userId;
    if (userId == null) {
      throw const LoyaltyException(
        'not_loaded',
        'loadFor(userId) must run first',
      );
    }
    return userId;
  }
}
