import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_profile/src/presentation/screens/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Flaky implements ProfileRepository {
  _Flaky(this.profile);
  final UserProfile profile;
  int calls = 0;

  @override
  Future<UserProfile> fetchProfile(String userId) async {
    calls++;
    if (calls == 1) throw Exception('تعذّر الاتصال');
    return profile;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async => profile;
}

const _identity = UserIdentity(
  userId: 'u1',
  email: 'user@example.com',
  displayName: 'سارة',
);

Widget _host(ProfileCubit cubit) => MaterialApp(
  home: BlocProvider.value(value: cubit, child: const ProfileScreen()),
);

void main() {
  testWidgets('a failed load shows the error with a retry that reloads', (
    tester,
  ) async {
    final bus = EventBus();
    addTearDown(bus.dispose);
    final repo = _Flaky(
      const UserProfile(
        userId: 'u1',
        displayName: 'سارة',
        email: 'user@example.com',
      ),
    );
    final cubit = ProfileCubit(repository: repo, eventBus: bus);
    addTearDown(cubit.close);
    await tester.pumpWidget(_host(cubit));
    await tester.runAsync(() => cubit.loadFor(_identity));
    await tester.pump();
    expect(find.text('تعذّر الاتصال'), findsOneWidget);
    await tester.tap(find.byKey(const Key('error-retry')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('سارة'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('missing phone and bio say so and offer to add them', (
    tester,
  ) async {
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = ProfileCubit(
      repository: _Flaky(
        const UserProfile(
          userId: 'u1',
          displayName: 'سارة',
          email: 'user@example.com',
        ),
      )..calls = 1,
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(_host(cubit));
    await tester.runAsync(() => cubit.loadFor(_identity));
    await tester.pump();
    expect(find.text('لم تضف رقم هاتف بعد'), findsOneWidget);
    expect(find.text('لم تكتب نبذة بعد'), findsOneWidget);
    expect(find.text('أضف'), findsNWidgets(2));
    expect(find.byKey(const Key('profile_avatar')), findsOneWidget);
    expect(find.byKey(const Key('profile_avatar_image')), findsNothing);
  });

  testWidgets('phone and bio from the backend are shown as they are', (
    tester,
  ) async {
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = ProfileCubit(
      repository: _Flaky(
        const UserProfile(
          userId: 'u1',
          displayName: 'سارة',
          email: 'user@example.com',
          phone: '01012345678',
          bio: 'مصممة أزياء',
        ),
      )..calls = 1,
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(_host(cubit));
    await tester.runAsync(() => cubit.loadFor(_identity));
    await tester.pump();
    expect(find.text('01012345678'), findsOneWidget);
    expect(find.text('مصممة أزياء'), findsOneWidget);
    expect(find.text('أضف'), findsNothing);
  });
}
