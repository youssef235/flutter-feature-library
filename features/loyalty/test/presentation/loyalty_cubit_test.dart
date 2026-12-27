import 'package:app_core/app_core.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoyaltyCubit', () {
    late LoyaltyCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      cubit = LoyaltyCubit(
        repository: FakeLoyaltyRepository(),
        eventBus: eventBus,
      );
      await cubit.loadFor('u-1');
    });

    test('loads the design wallet: 720 points, gold, 280 to platinum', () {
      final account = cubit.state.account!;
      expect(cubit.state.status, LoyaltyStatus.ready);
      expect(account.points, 720);
      expect(account.tierLabel, 'العضوية الذهبية');
      expect(account.nextTierLabel, 'العضوية البلاتينية');
      expect(account.pointsToNextTier, 280);
      expect(cubit.state.rewards, hasLength(3));
      expect(cubit.state.rewards.last.locked, isTrue);
      expect(cubit.state.history, hasLength(3));
      expect(cubit.state.history.first.pointsDelta, 30);
    });

    test('redeeming deducts once and emits LoyaltyRewardRedeemed', () async {
      final events = <LoyaltyRewardRedeemed>[];
      eventBus.on<LoyaltyRewardRedeemed>().listen(events.add);

      final ok = await cubit.redeem('DISCOUNT25');

      expect(ok, isTrue);
      expect(cubit.state.account!.points, 220);
      expect(cubit.state.account!.lifetimePoints, 720);
      expect(cubit.state.history.first.label, 'استبدال: خصم ٢٥ ج على طلبك');
      expect(cubit.state.history.first.pointsDelta, -500);
      await Future<void>.delayed(Duration.zero);
      expect(events.single.rewardId, 'DISCOUNT25');
      expect(events.single.pointsSpent, 500);
    });

    test('unaffordable rewards are refused with an Arabic message', () async {
      final ok = await cubit.redeem('FREEDLVR_WEEK'); // 800 > 720
      expect(ok, isFalse);
      expect(cubit.state.status, LoyaltyStatus.failure);
      expect(cubit.state.errorMessage, contains('غير كافية'));
      expect(cubit.state.account!.points, 720); // untouched
    });

    test('locked and unknown rewards are refused', () async {
      expect(await cubit.redeem('FREE_MEAL'), isFalse);
      expect(cubit.state.errorMessage, contains('مقفلة'));
      expect(await cubit.redeem('NOPE'), isFalse);
      expect(cubit.state.errorMessage, contains('غير موجودة'));
    });
  });
}
