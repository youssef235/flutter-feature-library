import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// A restaurant the server does not have answers in the app's own language.
void main() {
  late EventBus bus;
  late CatalogCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = CatalogCubit(repository: FakeCatalogRepository(), eventBus: bus);
  });

  tearDown(() => cubit.close());

  Future<String?> unknownRestaurant() async {
    await cubit.load('no-such-restaurant');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownRestaurant(), 'That restaurant is not there.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownRestaurant(), 'هذا المطعم غير موجود.');
  });
}
