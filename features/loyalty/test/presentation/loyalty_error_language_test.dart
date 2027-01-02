import 'package:app_core/app_core.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_test/flutter_test.dart';

/// A reward the server refuses answers in the app's own language: English for
/// an English app, and the same Arabic letters as before for an Arabic one.
void main() {
  late EventBus bus;
  late LoyaltyCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = LoyaltyCubit(repository: FakeLoyaltyRepository(), eventBus: bus);
  });

  tearDown(() => cubit.close());

  Future<String?> unknownReward() async {
    await cubit.loadFor('u1');
    await cubit.redeem('NO-SUCH-REWARD');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownReward(), 'That reward is not there');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownReward(), 'هذه المكافأة غير موجودة');
  });
}
