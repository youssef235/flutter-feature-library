import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';

/// A server that does not answer says so in the app's own language: English
/// for an English app, and the same Arabic letters as before for an Arabic one.
void main() {
  late FakeAdminRepository repository;
  late AdminCubit cubit;

  const collection = AdminCollection(
    id: 'products',
    label: 'Products',
    fields: [],
  );

  setUp(() {
    repository = FakeAdminRepository();
    cubit = AdminCubit(
      repository: repository,
      appId: 'app-1',
      collection: collection,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> unreachable() async {
    repository.failNext = true;
    await cubit.load();
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unreachable(), 'I cannot reach the server.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unreachable(), 'تعذّر الاتصال بالسيرفر.');
  });
}
