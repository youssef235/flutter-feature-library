/// The generated store app must ask for the store catalog itself: nothing
/// else does, so the home tab spun forever when it did not.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

class _CountingCatalogRepository implements StoreCatalogRepository {
  final _inner = FakeStoreCatalogRepository();
  int homeCalls = 0;

  @override
  Future<StoreHome> home() {
    homeCalls++;
    return _inner.home();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('signing in on the generated app loads the store catalog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final repo = _CountingCatalogRepository();
    final auth = AuthFeature()..init(ctx);
    final catalog = StoreCatalogFeature(repository: repo)..init(ctx);
    final features = <FeatureModule>[auth, catalog];
    await tester.pumpWidget(
      GeneratedApp(template: 'store', eventBus: bus, features: features),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.homeCalls, 0, reason: 'nothing loads before sign-in');
    await tester.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.homeCalls, greaterThanOrEqualTo(1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(catalog.cubit.state.status, StoreCatalogStatus.ready);
  });
}
