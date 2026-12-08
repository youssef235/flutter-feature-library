import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

const _token =
    'eyJhbGciOiJub25lIn0.eyJzdWIiOiJ1c2VyLTEiLCJleHAiOjQxMDI0NDQ4MDB9.';

Future<List<FeatureModule>> _features() async {
  final kv = InMemoryKeyValueStore();
  kv.write(
    AuthCubit.sessionKey,
    jsonEncode({
      'userId': 'user-1',
      'email': 'youssef@banna.app',
      'displayName': 'يوسف نادر',
      'token': _token,
    }),
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return <FeatureModule>[auth];
}

/// The content pages are reachable from the app's own page: an owner never has
/// to know an address, and an app with no catalog shows no such button.
void main() {
  Future<void> pumpApp(WidgetTester tester, List<String> components) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    late String appId;
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final created = await store.create(
        name: 'مطعم',
        template: AppTemplate.restaurant,
        components: components,
      );
      appId = created.id;
    });
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashAppDetailsPage(
          store: store,
          features: features,
          appId: appId,
        ),
      ),
    );
    await tester.pump();
    addTearDown(store.dispose);
  }

  testWidgets('a menu app reaches its content pages from its own page', (
    tester,
  ) async {
    await pumpApp(tester, const ['auth', 'catalog', 'cart']);
    expect(find.text('إدارة المحتوى'), findsOneWidget);
  });

  testWidgets('an app with no catalog gets no content button', (tester) async {
    await pumpApp(tester, const ['auth', 'my_bookings']);
    expect(find.text('إدارة المحتوى'), findsNothing);
  });
}
