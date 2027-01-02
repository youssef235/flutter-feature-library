import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

/// An order the server does not have answers in the app's own language:
/// English for an English app, and the same Arabic letters as before for an
/// Arabic one.
void main() {
  late EventBus bus;
  late StoreOrdersCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: bus,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> unknownOrder() async {
    await cubit.loadFor('u1');
    await cubit.openTracking('u1', 'NO-SUCH-ORDER');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownOrder(), 'That order does not exist');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownOrder(), 'هذا الطلب غير موجود');
  });
}
