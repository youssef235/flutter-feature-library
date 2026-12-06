import 'package:banna_app/app_deep_link.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  test('app links parse and print back', () {
    expect(AppLink.parse('/app/abc')!.appId, 'abc');
    expect(AppLink.parse('/app/abc')!.admin, isFalse);
    expect(AppLink.parse('/app/abc/admin')!.admin, isTrue);
    expect(AppLink.parse('/app/abc?x=1')!.appId, 'abc');
    expect(AppLink.parse('/apps'), isNull);
    expect(AppLink.parse('/app'), isNull);
    expect(AppLink.parse('/app/abc/other'), isNull);
    expect(AppLink.parse('/app/a/admin/x'), isNull);
    expect(AppLink.parse(null), isNull);
    expect(
      const AppLink('abc', admin: true).url(Uri.parse('https://x.pages.dev/')),
      'https://x.pages.dev/#/app/abc/admin',
    );
    expect(const AppLink('abc').url(Uri.parse('file:///tmp/a')), '/#/app/abc');
  });

  Widget host(AppsStore store, AppLink link, List<String> log) => MaterialApp(
    home: AppLinkPage(
      link: link,
      store: store,
      details: (_) => const Scaffold(body: Text('DETAILS')),
      admin: (app) {
        log.add(app.id);
        return const Scaffold(body: Text('ADMIN'));
      },
      onHome: () => log.add('home'),
    ),
  );

  testWidgets('loading, then the app page; a stranger id says it is missing', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    final log = <String>[];
    final app = await tester.runAsync(
      () => store.create(
        name: 'mine',
        template: AppTemplate.all.first,
        components: const [],
      ),
    );
    await tester.pumpWidget(host(store, AppLink(app!.id), log));
    await tester.pump();
    expect(find.text('DETAILS'), findsOneWidget);

    await tester.pumpWidget(host(store, const AppLink('not-mine'), log));
    await tester.pump();
    expect(find.byKey(const Key('link.missing')), findsOneWidget);
    await tester.tap(find.text('تطبيقاتي'));
    expect(log, contains('home'));
  });

  testWidgets('before the list loads it shows a spinner, not "missing"', (
    tester,
  ) async {
    // No api yet: the list has not loaded.
    final store = AppsStore.memory(api: MemoryAppsApi())
      ..api = null
      ..bindUser('u2');
    await tester.pumpWidget(host(store, const AppLink('x'), []));
    expect(find.byKey(const Key('link.loading')), findsOneWidget);
    expect(find.byKey(const Key('link.missing')), findsNothing);
  });

  testWidgets('an admin link opens the admin once, on top of the page', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    final log = <String>[];
    final app = await tester.runAsync(
      () => store.create(
        name: 'mine',
        template: AppTemplate.all.first,
        components: const [],
      ),
    );
    await tester.pumpWidget(host(store, AppLink(app!.id, admin: true), log));
    await tester.pumpAndSettle();
    expect(find.text('ADMIN'), findsOneWidget);
    expect(log, [app.id]);
    store.notifyListeners();
    await tester.pumpAndSettle();
    expect(log, [app.id], reason: 'opened once');
  });
}
