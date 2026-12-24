import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_profile/src/presentation/screens/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const identity = UserIdentity(
    userId: 'u1',
    email: 'user@example.com',
    displayName: 'Test User',
  );

  Future<ProfileCubit> pumpProfile(
    WidgetTester tester, {
    ProfileStrings? strings,
  }) async {
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final repository = FakeProfileRepository(
      store: InMemoryKeyValueStore(),
      latency: Duration.zero,
    )..registerIdentity(identity);
    final cubit = ProfileCubit(repository: repository, eventBus: eventBus);
    addTearDown(cubit.close);
    await tester.runAsync(() => cubit.loadFor(identity));
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(
          value: cubit,
          child: ProfileScreen(strings: strings),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return cubit;
  }

  testWidgets('the profile screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, both rows and both actions.
    addTearDown(AppMoney.reset);

    await pumpProfile(tester);
    expect(find.text('الملف الشخصي'), findsWidgets);

    await pumpProfile(tester, strings: ProfileStrings.en);
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    for (final arabic in ['الملف الشخصي', 'رقم الهاتف', 'تسجيل الخروج']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
