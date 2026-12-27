import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/preview_session.dart';
import 'package:banna_app/shell/embed_route.dart';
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

  testWidgets('the embedded store preview signs in to tpl-store on its own', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final auth = AuthFeature()..init(ctx);
    final catalog = StoreCatalogFeature()..init(ctx);
    final asked = <String>[];
    // The embed's client never held the owner's token.
    final client = HttpApiClient(baseUrl: 'https://x.test');
    expect(client.bearerToken, isNull);
    PreviewSession.client = client;
    PreviewSession.debugFetchToken = (id) async {
      asked.add(id);
      return 'appuser';
    };
    await t.pumpWidget(
      BannaApp(
        eventBus: bus,
        features: [auth, catalog],
        apiClient: client,
        embed: EmbedRoute.parse(
          Uri.parse('https://x.test/#/preview-embed/tpl-store'),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(asked, ['tpl-store']);
    expect(client.bearerToken, 'appuser');
    expect(find.byType(PreviewShell), findsOneWidget);
  });

  testWidgets('the embed opens when the browser URL is the first route', (
    t,
  ) async {
    // On web the URL fragment is the first route name; before the fix it was
    // an unknown route and the iframe stayed blank (live bug).
    t.binding.platformDispatcher.defaultRouteNameTestValue =
        '/preview-embed/tpl-store';
    addTearDown(t.binding.platformDispatcher.clearDefaultRouteNameTestValue);
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final auth = AuthFeature()..init(ctx);
    final catalog = StoreCatalogFeature()..init(ctx);
    PreviewSession.debugFetchToken = (id) async => 'appuser';
    await t.pumpWidget(
      BannaApp(
        eventBus: bus,
        features: [auth, catalog],
        apiClient: HttpApiClient(baseUrl: 'https://x.test'),
        embed: EmbedRoute.parse(
          Uri.parse('https://x.test/#/preview-embed/tpl-store'),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
    expect(find.byType(PreviewShell), findsOneWidget);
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
      find.text('معاينة ببيانات تجريبية للقالب، وليست محتوى تطبيقك'),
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
