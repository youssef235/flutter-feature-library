import 'package:app_core/app_core.dart';
import '../../profile_strings.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user_profile.dart';

/// Avatar + name + email. Pure presentation: receives an entity and renders
/// it. The avatar is the backend's `avatarUrl` when there is one, otherwise
/// the first letter of the real name. Nothing here is invented. The Atelier
/// language has no gradients or shadows: the avatar is a hairline circle.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile, this.strings});

  final UserProfile profile;

  /// Null reads the app's own language.
  final ProfileStrings? strings;

  @override
  Widget build(BuildContext context) {
    final url = profile.avatarUrl;
    final tint = MidnightTint.app;
    // core-8-profile: a 58 tile at 18 radius on the tint's own gradient, the
    // name at 16.5/800, the contact line at 11 muted, all on one row.
    final initial = Container(
      key: const Key('profile_avatar'),
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: tint.gradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        _initial,
        style: TextStyle(
          fontFamily: MidnightType.displayFamily,
          color: tint.ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return Row(
      children: [
        if (url != null && url.isNotEmpty)
          ClipRRect(
            key: const Key('profile_avatar_image'),
            borderRadius: BorderRadius.circular(18),
            child: ContentImage(
              imageUrl: url,
              iconKey: 'profile',
              color: Midnight.muted,
              iconSize: 22,
              width: 58,
              height: 58,
              fallback: initial,
            ),
          )
        else
          initial,
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.displayName.isEmpty
                    ? (strings ?? ProfileStrings.forAppLanguage).noName
                    : profile.displayName,
                overflow: TextOverflow.ellipsis,
                style: MidnightType.bodyStrong.copyWith(
                  color: Midnight.ink,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                profile.email,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: MidnightType.body.copyWith(
                  color: Midnight.muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String get _initial => profile.displayName.trim().isEmpty
      ? '?'
      : profile.displayName.trim().substring(0, 1).toUpperCase();
}
