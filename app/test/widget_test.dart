import 'package:demo_app/main.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('composes the auth feature: login flow reaches the home screen',
      (tester) async {
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final features = <FeatureModule>[AuthFeature()..init(context)];

    await tester.pumpWidget(DemoApp(eventBus: eventBus, features: features));
    await tester.pumpAndSettle();

    // Starts on the auth feature's login screen.
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('auth.email')), 'demo@app.dev');
    await tester.enterText(
        find.byKey(const Key('auth.password')), 'password123');
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    // The host reacted to UserSignedIn and swapped in its own screen.
    expect(find.text('Demo Home'), findsOneWidget);
  });
}
