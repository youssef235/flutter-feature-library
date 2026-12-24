// A refused build says why, in the sheet the owner is looking at. Before
// this, the refusal went to a snackbar under a modal sheet: the owner pressed
// «ابدأ البناء», the button went back to normal, and nothing was said (24 Dec
// 2026, app refused with FEATURE_DEPENDENCY_MISSING).
import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/build_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  testWidgets('a refused build says why inside the sheet', (tester) async {
    final api = MemoryAppsApi();
    final created = await api.create(
      'user-1',
      name: 'متجر',
      settings: {
        'template': 'store',
        'features': ['auth', 'store_catalog'],
      },
    );
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    addTearDown(store.dispose);
    await store.load();
    final app = store.byId(created.id)!;

    api.failNext['startBuild'] = const ApiException(
      'Some selected features need others: store_orders needs store_cart.',
      statusCode: 400,
      code: 'FEATURE_DEPENDENCY_MISSING',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showBuildSheet(context, store: store, app: app),
                child: const Text('افتح'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('build_sheet_start')));
    await tester.pumpAndSettle();

    // The sheet stays open, and the reason is written in it — in Arabic, with
    // the screen that fixes it, never the server's English sentence or its
    // feature ids.
    expect(find.byKey(const Key('build_sheet_error')), findsOneWidget);
    expect(find.textContaining('تعديل المكوّنات'), findsOneWidget);
    expect(find.textContaining('store_orders'), findsNothing);
    expect(find.textContaining('Some selected features'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
