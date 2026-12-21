import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_profile/src/presentation/screens/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const identity = UserIdentity(
    userId: 'u1',
    email: 'user@example.com',
    displayName: 'Test User',
  );

  testWidgets('profile screen renders the loaded profile', (tester) async {
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final repository = FakeProfileRepository(
      store: InMemoryKeyValueStore(),
      latency: Duration.zero,
    )..registerIdentity(identity);
    final cubit = ProfileCubit(repository: repository, eventBus: eventBus);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(value: cubit, child: const ProfileScreen()),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await cubit.loadFor(identity);
    await tester.pumpAndSettle();

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('تعديل الملف الشخصي'), findsOneWidget);
  });

  testWidgets('the two add buttons say which field they add', (tester) async {
    // Measured on the live store app: the profile's accessibility tree had
    // two buttons called «أضف», one for the phone and one for the bio, so a
    // reader could not tell them apart.
    final handle = tester.ensureSemantics();
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final repository = FakeProfileRepository(
      store: InMemoryKeyValueStore(),
      latency: Duration.zero,
    )..registerIdentity(identity);
    final cubit = ProfileCubit(repository: repository, eventBus: eventBus);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(value: cubit, child: const ProfileScreen()),
      ),
    );
    await cubit.loadFor(identity);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('أضف رقم موبايل'), findsOneWidget);
    expect(find.bySemanticsLabel('أضف نبذة'), findsOneWidget);
    // Each row is its own node too: on the live app the whole block was one
    // button with every row glued together.
    expect(
      find.bySemanticsLabel('رقم الهاتف: لم تضف رقم هاتف بعد'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('نبذة: لم تكتب نبذة بعد'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the footer rows render once the profile is ready', (
    tester,
  ) async {
    // Regression: the footer was only passed on the error path, so a loaded
    // account tab showed none of the screens that have no tab.
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final repository = FakeProfileRepository(
      store: InMemoryKeyValueStore(),
      latency: Duration.zero,
    )..registerIdentity(identity);
    final cubit = ProfileCubit(repository: repository, eventBus: eventBus);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(
          value: cubit,
          child: const ProfileScreen(
            footer: SizedBox(key: Key('account_rows'), height: 10),
          ),
        ),
      ),
    );
    await cubit.loadFor(identity);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account_rows')), findsOneWidget);
  });

  testWidgets('sign out button asks the host to end the session', (
    tester,
  ) async {
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final repository = FakeProfileRepository(
      store: InMemoryKeyValueStore(),
      latency: Duration.zero,
    )..registerIdentity(identity);
    final cubit = ProfileCubit(repository: repository, eventBus: eventBus);
    addTearDown(cubit.close);
    var requested = 0;
    eventBus.on<ProfileSignOutRequested>().listen((_) => requested++);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(value: cubit, child: const ProfileScreen()),
      ),
    );
    await cubit.loadFor(identity);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_sign_out')));
    await tester.pumpAndSettle();
    expect(requested, 1);
  });
}
