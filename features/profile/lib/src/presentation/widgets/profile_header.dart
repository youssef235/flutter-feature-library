import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user_profile.dart';

/// Avatar + name + email. Pure presentation: receives an entity and renders
/// it. The avatar is the backend's `avatarUrl` when there is one, otherwise
/// the first letter of the real name. Nothing here is invented. The Atelier
/// language has no gradients or shadows: the avatar is a hairline circle.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final url = profile.avatarUrl;
    final initial = Container(
      key: const Key('profile_avatar'),
      width: 76,
      height: 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Atelier is rectangles: a square portrait, hairline frame, 2px edge.
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.line),
      ),
      child: Text(
        _initial,
        style: TextStyle(
          fontFamily: MidnightType.displayFamily,
          color: Midnight.ink,
          fontSize: 26,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return Column(
      children: [
        if (url != null && url.isNotEmpty)
          ClipRRect(
            key: const Key('profile_avatar_image'),
            borderRadius: BorderRadius.circular(2),
            child: ContentImage(
              imageUrl: url,
              iconKey: 'profile',
              color: Midnight.muted,
              iconSize: 26,
              width: 76,
              height: 76,
              fallback: initial,
            ),
          )
        else
          initial,
        const SizedBox(height: 14),
        Text(
          profile.displayName.isEmpty ? 'مستخدم بدون اسم' : profile.displayName,
          textAlign: TextAlign.center,
          style: MidnightType.section.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 4),
        Text(
          profile.email,
          textDirection: TextDirection.ltr,
          style: MidnightType.body.copyWith(color: Midnight.muted),
        ),
      ],
    );
  }

  String get _initial => profile.displayName.trim().isEmpty
      ? '?'
      : profile.displayName.trim().substring(0, 1).toUpperCase();
}
