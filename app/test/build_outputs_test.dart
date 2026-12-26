import 'package:app_core/app_core.dart' show ApiException;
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
    expect(
      find.textContaining('غير متاح: محتاج بناء ناجح الأول'),
      findsWidgets,
    );
    expect(
      find.textContaining('غير متاح: التطبيق لسه من غير مفتاح'),
      findsOneWidget,
    );
    expect(find.text('حمّل APK'), findsNothing);
  });

  testWidgets('a successful build offers both files of that one build', (
    tester,
  ) async {
    final api = MemoryAppsApi();
    late AppsStore store;
    await tester.runAsync(
      () async => store = await storeWith(
        api,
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
    expect(find.textContaining('جاهز للتحميل'), findsWidgets);
    // One build produces the APK and the AAB together, so the bundle is a
    // download of the same build. Nothing here may ask for a second build.
    expect(find.text('حمّل AAB'), findsOneWidget);
    expect(find.text('اطلب نسخة AAB'), findsNothing);
    await tester.tap(find.text('حمّل AAB'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(api.lastDownloadArtifact, 'aab');
    expect(api.artifacts, isEmpty);
  });

  testWidgets('the bundle comes from the finished build, never a new run', (
    tester,
  ) async {
    final api = MemoryAppsApi();
    late AppsStore store;
    await tester.runAsync(
      () async => store = await storeWith(
        api,
        build: const AppBuild(
          buildId: 'b-2',
          appId: 'a-1',
          status: BuildStatus.success,
        ),
      ),
    );
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('حمّل AAB'), findsOneWidget);
    expect(find.textContaining('من نفس البناء'), findsWidgets);
    await tester.tap(find.text('حمّل AAB'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // The press asked for the AAB of the same build and started nothing.
    expect(api.lastDownloadArtifact, 'aab');
    expect(api.artifacts, isEmpty);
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

  testWidgets('the key card warns it is once-only and exports on a press', (
    tester,
  ) async {
    final api = MemoryAppsApi()
      ..signingInfo = const SigningInfo(
        configured: true,
        keyAlias: 'banna',
        certificateSha256: 'AA:BB',
      );
    late AppsStore store;
    await tester.runAsync(() async => store = await storeWith(api));
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    final button = find.widgetWithText(OutlinedButton, 'تحميل مفتاح التوقيع');
    expect(button, findsOneWidget);
    expect(find.textContaining('مرة واحدة بس'), findsOneWidget);
    expect(find.textContaining('٥ دقايق'), findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(api.keystoreExports, 1);
    // The passwords are the only copy the owner gets, so they are shown even
    // when this platform has no browser to save the file with.
    expect(find.byKey(const Key('keystore.secrets')), findsOneWidget);
    expect(find.text('store-pass'), findsOneWidget);
    expect(find.text('key-pass'), findsOneWidget);
  });

  testWidgets('an expired link is named and the card offers a re-export', (
    tester,
  ) async {
    final api = MemoryAppsApi()
      ..signingInfo = const SigningInfo(configured: true, keyAlias: 'banna')
      ..failNext['exportKeystore'] = const ApiException(
        'انتهى',
        statusCode: 410,
        code: 'SIGNING_LINK_INVALID',
      );
    late AppsStore store;
    await tester.runAsync(() async => store = await storeWith(api));
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'تحميل مفتاح التوقيع'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('انتهت صلاحية الرابط، اضغط مجددًا'), findsWidgets);
    expect(find.text('إعادة تصدير المفتاح'), findsOneWidget);
  });

  testWidgets('a server without the route says the key is unavailable', (
    tester,
  ) async {
    final api = MemoryAppsApi()
      ..signingInfo = const SigningInfo(configured: true, keyAlias: 'banna')
      ..failNext['exportKeystore'] = const ApiException(
        'غير موجود',
        statusCode: 404,
      );
    late AppsStore store;
    await tester.runAsync(() async => store = await storeWith(api));
    await tester.pumpWidget(wrap(store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'تحميل مفتاح التوقيع'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('المفتاح غير متاح.'), findsWidgets);
    expect(find.textContaining('نزل الملف'), findsNothing);
  });
}
