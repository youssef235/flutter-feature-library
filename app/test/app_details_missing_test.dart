import 'dart:async';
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

/// The same app with nobody signed in: no saved session to restore.
Future<List<FeatureModule>> _signedOutFeatures() async {
  final kv = InMemoryKeyValueStore();
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  return <FeatureModule>[auth];
}

/// A cold link to an app's page (`#/apps/<id>`) used to say «التطبيق مش موجود —
/// يمكن اتحذف» while the app list was still on its way, so a correct app read
/// as a deleted one. These pin the three states the page can be in.
void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    AppsStore store,
    String appId, {
    bool signedIn = true,
  }) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final features = signedIn ? await _features() : await _signedOutFeatures();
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
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  testWidgets('a cold link waits for the list instead of saying the app is gone',
      (tester) async {
    final api = MemoryAppsApi()..hold = Completer<void>();
    final store = AppsStore.memory(api: api);
    addTearDown(store.dispose);

    await pumpPage(tester, store, 'unknown-app');

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      find.text('التطبيق مش موجود'),
      findsNothing,
      reason: 'the list is still loading, so nothing is known yet',
    );

    api.hold!.complete();
    api.hold = null;
    await settle(tester);

    expect(find.text('التطبيق مش موجود'), findsOneWidget);
    expect(find.text('يمكن اتحذف، أو الرابط قديم.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a load that failed says so and its retry asks again',
      (tester) async {
    final api = MemoryAppsApi()
      ..failAlways['list'] = const ApiException('boom', statusCode: 500);
    final store = AppsStore.memory(api: api);
    addTearDown(store.dispose);

    await pumpPage(tester, store, 'unknown-app');
    await settle(tester);

    expect(find.text('مش قادرين نجيب تطبيقاتك'), findsOneWidget);
    expect(
      find.text('التطبيق مش موجود'),
      findsNothing,
      reason: 'a failed read is not the same answer as a missing app',
    );

    final before = api.listCalls;
    await tester.tap(find.byKey(const Key('app_details.retry')));
    await settle(tester);
    expect(api.listCalls, before + 1, reason: 'the retry is a new request');
  });

  testWidgets('a link opened signed out asks for a sign-in instead of spinning',
      (tester) async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    addTearDown(store.dispose);

    await pumpPage(tester, store, 'unknown-app', signedIn: false);
    await settle(tester);

    expect(find.text('سجّل الدخول الأول'), findsOneWidget);
    expect(find.byKey(const Key('app_details.signin')), findsOneWidget);
    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason: 'no session means there is no list to wait for',
    );
    expect(
      api.listCalls,
      0,
      reason: 'nothing is asked of the server without a session',
    );
  });
}
