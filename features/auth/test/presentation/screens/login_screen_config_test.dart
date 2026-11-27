import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Screen-level proof that the mounted [AuthConfig] shapes the login UI,
/// per rule 9 (typed options at mount time).
void main() {
  Widget host(AuthConfig config) {
    final feature =
        AuthFeature(
          config: config,
          repository: FakeAuthRepository(latency: Duration.zero),
        )..init(
          FeatureContext(
            eventBus: EventBus(),
            storage: InMemoryKeyValueStore(),
          ),
        );
    final builder = feature.routes[AuthFeature.loginRoute]!;
    return MaterialApp(
      theme: AppTheme.light(),
      home: Builder(builder: builder),
    );
  }

  testWidgets('email mode (default) shows the email field and no social '
      'section', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const AuthConfig()));

    expect(find.byKey(const Key('auth.identifier')), findsOneWidget);
    expect(find.text('الإيميل'), findsOneWidget);
    expect(find.byKey(const Key('auth.socialSection')), findsNothing);
  });

  testWidgets('phone mode relabels and revalidates the identifier field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(const AuthConfig(identifierMode: IdentifierMode.phone)),
    );

    expect(find.text('رقم الموبايل'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      'not-a-phone',
    );
    await tester.enterText(
      find.byKey(const Key('auth.password')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pump();
    expect(find.text('اكتب رقم موبايل صحيح'), findsOneWidget);
  });

  testWidgets('social_login enabled surfaces the social section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const AuthConfig(socialLogin: true)));

    expect(find.byKey(const Key('auth.socialSection')), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    // The form stays: social login complements the identifier form.
    expect(find.byKey(const Key('auth.identifier')), findsOneWidget);
  });

  testWidgets('social identifier mode replaces the form with social '
      'sign-in', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(const AuthConfig(identifierMode: IdentifierMode.social)),
    );

    expect(find.byKey(const Key('auth.identifier')), findsNothing);
    expect(find.byKey(const Key('auth.password')), findsNothing);
    expect(find.byKey(const Key('auth.socialSection')), findsOneWidget);
  });
}
