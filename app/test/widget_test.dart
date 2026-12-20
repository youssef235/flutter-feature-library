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
    // The site's front door is the platform's own sign-in page (the landing
    // page still lives at /welcome, but it is not where the app opens).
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

    // The host reacted to UserSignedIn and swapped in the person's own apps
    // (تطبيقاتي), not the marketing landing page: a finished sign-in has to
    // look like one.
    expect(find.text('تطبيقاتي'), findsWidgets);
    expect(find.byKey(const Key('dash.signOut')), findsOneWidget);
  });

  testWidgets(
    'regression: registering lands on تطبيقاتي, and the account can sign in '
    'after signing out',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(find.text('أهلًا بعودتك'), findsOneWidget);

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

      // Regression check: success must land on the person's apps, never back
      // on login and never on the public landing page.
      expect(find.text('تطبيقاتي'), findsWidgets);
      expect(find.text('أهلًا بعودتك'), findsNothing);

      // Sign out, then sign in with the account created moments ago.
      await tester.tap(find.byKey(const Key('dash.signOut')));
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
