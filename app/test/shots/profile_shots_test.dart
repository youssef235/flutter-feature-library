import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_profile/src/presentation/screens/edit_profile_screen.dart';
import 'package:feature_profile/src/presentation/screens/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';

class _Repo implements ProfileRepository {
  @override
  Future<UserProfile> fetchProfile(String userId) async => const UserProfile(
    userId: 'u1',
    displayName: 'سارة أحمد',
    email: 'sara@example.com',
    phone: '01012345678',
    bio: 'مصممة أزياء وصاحبة متجر صغير.',
  );

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async => profile;
}

void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(loadShotFonts);

  const identity = UserIdentity(
    userId: 'u1',
    email: 'sara@example.com',
    displayName: 'سارة أحمد',
  );

  for (final edit in [false, true]) {
    testWidgets('profile ${edit ? 'edit' : 'view'}', (tester) async {
      final bus = EventBus();
      final cubit = ProfileCubit(repository: _Repo(), eventBus: bus);
      await shoot(
        tester,
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: BlocProvider.value(
            value: cubit,
            child: edit ? const EditProfileScreen() : const ProfileScreen(),
          ),
        ),
        const Size(390, 844),
        '/tmp/shots/profile_${edit ? 'edit' : 'view'}.png',
        before: () => cubit.loadFor(identity),
      );
    });
  }
}
