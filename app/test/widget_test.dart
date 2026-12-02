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

  testWidgets('composes the auth feature: login flow reaches the home screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    // The site's front door is the landing page; the start button leads to login.
    expect(find.byKey(const Key('welcome.start')), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome.start')));
    await tester.pumpAndSettle();

    // Starts on the auth feature's login screen.
    expect(find.text('أهلًا بعودتك'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      'user@banna.app',
    );
    await tester.enterText(
      find.byKey(const Key('auth.password')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    // The host reacted to UserSignedIn and swapped in its Arabic home screen.
    expect(find.text('تطبيقاتي'), findsWidgets);
    expect(find.byKey(const Key('home.signOut')), findsOneWidget);
  });

  testWidgets(
    'regression: registering lands on home, and the account can sign in '
    'after signing out',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('welcome.start')), findsOneWidget);
      await tester.tap(find.byKey(const Key('welcome.start')));
      await tester.pumpAndSettle();

      // Go to the register screen and create an account.
      await tester.tap(find.byKey(const Key('auth.toRegister')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('auth.name')), 'Youssef');
      await tester.enterText(
        find.byKey(const Key('auth.identifier')),
        'youssef@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('auth.password')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('auth.submit')));
      await tester.pumpAndSettle();

      // Regression check: success must land on home, never back on login.
      expect(find.text('تطبيقاتي'), findsWidgets);
      expect(find.text('أهلًا بعودتك'), findsNothing);

      // Sign out, then sign in with the account created moments ago.
      await tester.tap(find.byKey(const Key('home.signOut')));
      await tester.pumpAndSettle();
      expect(find.text('أهلًا بعودتك'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('auth.identifier')),
        'youssef@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('auth.password')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('auth.submit')));
      await tester.pumpAndSettle();

      expect(find.text('تطبيقاتي'), findsWidgets);
    },
  );
}
