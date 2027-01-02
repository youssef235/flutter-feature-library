import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// A category or product the server no longer has answers in the app's own
/// language: English for an English app, and the same Arabic letters as before
/// for an Arabic one.
void main() {
  late EventBus bus;
  late StoreCatalogCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> unknownProduct() async {
    await cubit.load();
    await cubit.openProduct('no-such-product');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);

    expect(await unknownProduct(), 'That does not exist');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);

    expect(await unknownProduct(), 'هذا المنتج غير موجود');
  });
}
