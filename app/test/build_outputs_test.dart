import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/build_outputs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The outputs section shows what the server really has and says "غير متاح"
/// for everything else: no sample data, no invented fingerprint.
void main() {
  Future<AppsStore> storeWith(MemoryAppsApi api, {AppBuild? build}) async {
    final store = AppsStore.memory(api: api);
    store.bindUser('u-1');
    await pumpEventQueue();
    final app = await store.create(
      name: 'متجر',
      template: AppTemplate.all.first,
      components: const [],
    );
    store.byId(app.id)!.build = build;
    return store;
  }

  Widget wrap(AppsStore store) => MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => SingleChildScrollView(
          child: BuildOutputsSection(
            app: store.apps.first,
            store: store,
            wide: false,
          ),
        ),
      ),
    ),
  );

  testWidgets('without a finished build every file says غير متاح', (
    tester,
  ) async {
    late AppsStore store;
    await tester.runAsync(() async => store = await storeWith(MemoryAppsApi()));
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('غير متاح: محتاج بناء أندرويد'), findsOneWidget);
    expect(find.textContaining('غير متاح: السيرفر لسه مبيوفّرش'), findsOneWidget);
    expect(find.textContaining('غير متاح: التطبيق لسه من غير مفتاح'), findsOneWidget);
    expect(find.text('حمّل APK'), findsNothing);
  });

  testWidgets('a successful build offers the real APK download', (
    tester,
  ) async {
    late AppsStore store;
    await tester.runAsync(
      () async => store = await storeWith(
        MemoryAppsApi(),
        build: const AppBuild(
          buildId: 'b-1',
          appId: 'a-1',
          status: BuildStatus.success,
        ),
      ),
    );
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('حمّل APK'), findsOneWidget);
    expect(find.textContaining('جاهز للتحميل'), findsOneWidget);
    expect(find.textContaining('غير متاح: السيرفر لسه مبيوفّرش'), findsOneWidget);
  });

  testWidgets('the signing card shows the fingerprint the server reports', (
    tester,
  ) async {
    final api = MemoryAppsApi()
      ..signingInfo = const SigningInfo(
        configured: true,
        keyAlias: 'banna',
        certificateSha256: 'AB:CD:EF',
      );
    late AppsStore store;
    await tester.runAsync(() async => store = await storeWith(api));
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('SHA-256: AB:CD:EF'), findsOneWidget);
  });
}
