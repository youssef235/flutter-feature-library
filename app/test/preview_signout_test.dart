import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('sign-out inside a preview only closes the preview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final features = <FeatureModule>[
      AuthFeature()..init(context),
      ProfileFeature()..init(context),
    ];
    var signedOut = 0;
    eventBus.on<UserSignedOut>().listen((_) => signedOut++);
    await tester.pumpWidget(BannaApp(eventBus: eventBus, features: features));
    await tester.pumpAndSettle();

    final nav = Navigator.of(tester.element(find.byType(Scaffold).first));
    nav.pushNamed('/preview/bookings');
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PreviewShell), findsOneWidget);

    eventBus.emit(const ProfileSignOutRequested());
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(PreviewShell), findsNothing);
    expect(signedOut, 0);
  });

  testWidgets('sign-out outside a preview still ends the session', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final features = <FeatureModule>[
      AuthFeature()..init(context),
      ProfileFeature()..init(context),
    ];
    var signedOut = 0;
    eventBus.on<UserSignedOut>().listen((_) => signedOut++);
    await tester.pumpWidget(BannaApp(eventBus: eventBus, features: features));
    await tester.pumpAndSettle();
    eventBus.emit(const ProfileSignOutRequested());
    await tester.pump(const Duration(milliseconds: 400));
    expect(signedOut, 1);
  });
}
