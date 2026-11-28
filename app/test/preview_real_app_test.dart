import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/preview_session.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// R2-PREVIEW: the preview of a store app is always the template app's
/// (`tpl-store`), never the owner's real app id (the backend answers 403
/// PREVIEW_NOT_ALLOWED for a real app, by design).
void main() {
  tearDown(() {
    PreviewSession.client = null;
    PreviewSession.debugFetchToken = null;
  });

  testWidgets('معاينة التطبيق on a real store app signs in to tpl-store', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final ctx = FeatureContext(
      eventBus: EventBus(),
      storage: InMemoryKeyValueStore(),
    );
    final auth = AuthFeature()..init(ctx);
    final catalog = StoreCatalogFeature()..init(ctx);
    await t.runAsync(() => auth.cubit.signIn('user@banna.app', 'password123'));
    final store = AppsStore.memory()..bindUser('user-1');
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const [],
      ),
    );
    final asked = <String>[];
    PreviewSession.client = HttpApiClient(baseUrl: 'https://x.test');
    PreviewSession.debugFetchToken = (id) async {
      asked.add(id);
      return 'appuser';
    };
    await t.pumpWidget(
      MaterialApp(
        routes: {
          '/preview/store': (_) => const Scaffold(body: Text('preview open')),
          for (final r in catalog.routes.keys) r: (_) => const SizedBox(),
        },
        home: AppDetailsPage(
          features: [auth, catalog],
          store: store,
          appId: app!.id,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.text('معاينة التطبيق'));
    await t.tap(find.text('معاينة التطبيق'));
    await t.pump(const Duration(milliseconds: 300));
    expect(asked, ['tpl-store']);
    expect(asked, isNot(contains(app.id)));
    store.dispose();
  });

  testWidgets('the platform preview says the data is the template\'s', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: PreviewShell(
          tabs: const [PreviewTab('الرئيسية', Icons.home, '/a')],
          builders: {'/a': (_) => const Text('screen')},
          notice: previewDataNotice,
        ),
      ),
    );
    expect(find.byKey(const Key('preview_notice')), findsOneWidget);
    expect(
      find.text('معاينة ببيانات تجريبية للقالب، مش محتوى تطبيقك'),
      findsOneWidget,
    );
  });

  testWidgets('a generated app shell shows no such notice', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: PreviewShell(
          tabs: const [PreviewTab('الرئيسية', Icons.home, '/a')],
          builders: {'/a': (_) => const Text('screen')},
        ),
      ),
    );
    expect(find.byKey(const Key('preview_notice')), findsNothing);
  });
}
