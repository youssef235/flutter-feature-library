import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
import 'package:banna_app/ui/dash/apps_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The name every pushed route carries, so a test can prove the address the
/// owner is looking at survives the push.
class _RouteNames extends NavigatorObserver {
  final List<String?> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route.settings.name);
  }
}

void main() {
  testWidgets('a row opens the app under /apps/<id>, so the address keeps a '
      'hash the router can open', (tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = <FeatureModule>[
      AuthFeature()..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      ),
    ];
    // The page binds the store to the signed-in user's id, so the app has to
    // belong to that user: sign in first, then create.
    final auth = features.whereType<AuthFeature>().first;
    await tester.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    await tester.pump(const Duration(milliseconds: 100));
    final session = auth.cubit.state as AuthSignedIn;
    store.bindUser(session.session.userId);
    final app = await store.create(
      name: 'تطبيقي',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    final routes = _RouteNames();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [routes],
        home: Builder(
          builder: (context) => Scaffold(
            body: DashAppsPage(features: features, store: store),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashAppRow), findsOneWidget);
    await tester.tap(find.byType(DashAppRow));
    await tester.pumpAndSettle();

    expect(find.byType(DashAppDetailsPage), findsOneWidget);
    // The unnamed push this replaces dropped the fragment from the browser's
    // address (`?d1=1#/apps` became `?d1=1`), and onGenerateRoute could not map
    // that to anything: it fell through to the platform's 404 page.
    expect(routes.pushed.last, '/apps/${app.id}');
    store.dispose();
  });
}
