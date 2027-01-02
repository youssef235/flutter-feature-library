import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_test/flutter_test.dart';

/// An address the server does not have answers in the app's own language.
void main() {
  late EventBus bus;
  late AddressesCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = AddressesCubit(
      repository: FakeAddressesRepository(),
      eventBus: bus,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> unknownAddress() async {
    await cubit.loadFor('u1');
    await cubit.remove(9999);
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownAddress(), 'That address does not exist');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownAddress(), 'هذا العنوان غير موجود');
  });
}
