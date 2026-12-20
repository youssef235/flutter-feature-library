import 'package:banna_app/main.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BannaApp buildApp() {
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final features = <FeatureModule>[AuthFeature()..init(context)];
    return BannaApp(eventBus: eventBus, features: features);
  }

  Future<void> openAt(WidgetTester tester, String route) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.defaultRouteNameTestValue = route;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearDefaultRouteNameTestValue();
    });
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
  }

  testWidgets('an unknown address shows the not-found page, not a blank', (
    tester,
  ) async {
    await openAt(tester, '/no/such/page');
    expect(find.byKey(const Key('notfound.card')), findsOneWidget);
    await tester.tap(find.byKey(const Key('notfound.back')));
    await tester.pumpAndSettle();
    // Back from an unknown address is the front door: the sign-in page.
    expect(find.text('أهلًا بعودتك'), findsOneWidget);
  });

  testWidgets('signed out, opening a platform screen shows the sign-in', (
    tester,
  ) async {
    await openAt(tester, '/home');
    expect(find.text('أهلًا بعودتك'), findsOneWidget);
    expect(find.text('تطبيقاتي'), findsNothing);
  });

  testWidgets('the onboarding screen is gone: an old /welcome link goes home', (
    tester,
  ) async {
    await openAt(tester, '/welcome');
    // His decision (20 Dec): the onboarding screen must not appear anywhere.
    // The old address resolves to the home screen, and a signed-out visitor
    // meets the sign-in page there.
    expect(find.byKey(const Key('welcome.start')), findsNothing);
    expect(find.text('أهلًا بعودتك'), findsOneWidget);
  });
}
