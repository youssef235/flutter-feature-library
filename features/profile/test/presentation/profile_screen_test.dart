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
        store: InMemoryKeyValueStore(), latency: Duration.zero)
      ..registerIdentity(identity);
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
    expect(find.text('Edit profile'), findsOneWidget);
  });
}
