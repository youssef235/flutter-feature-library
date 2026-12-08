import 'package:app_core/app_core.dart';
import 'package:feature_profile/src/domain/entities/user_profile.dart';
import 'package:feature_profile/src/presentation/widgets/profile_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('core-8 header: 58 tile at 18 radius, name 16.5/800', (
    tester,
  ) async {
    const profile = UserProfile(
      userId: 'u-1',
      displayName: 'يوسف نادر',
      email: 'youssef@example.com',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProfileHeader(profile: profile)),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('profile_avatar'))),
        const Size(58, 58));
    final avatar = tester.widget<Container>(
      find.byKey(const Key('profile_avatar')),
    );
    final decoration = avatar.decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(18));
    expect(decoration.gradient, isNotNull);

    final name = tester.widget<Text>(find.text('يوسف نادر'));
    expect(name.style?.fontSize, 16.5);
    expect(name.style?.fontWeight, FontWeight.w800);

    final email = tester.widget<Text>(find.text('youssef@example.com'));
    expect(email.style?.fontSize, 11);
  });
}
