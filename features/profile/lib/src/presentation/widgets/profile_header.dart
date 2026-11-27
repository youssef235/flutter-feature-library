import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user_profile.dart';

/// Avatar + name + email. Pure presentation: receives an entity and renders
/// it. The avatar is the backend's `avatarUrl` when there is one, otherwise
/// the first letter of the real name. Nothing here is invented.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.platform;
    final url = profile.avatarUrl;
    final initial = Container(
      key: const Key('profile_avatar'),
      width: 84,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: tint.gradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: tint.acc2.withValues(alpha: .35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        _initial,
        style: TextStyle(
          color: tint.ink,
          fontSize: 34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return Column(
      children: [
        if (url != null && url.isNotEmpty)
          ClipOval(
            key: const Key('profile_avatar_image'),
            child: Image.network(
              url,
              width: 84,
              height: 84,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initial,
            ),
          )
        else
          initial,
        const SizedBox(height: 14),
        Text(
          profile.displayName.isEmpty ? 'مستخدم بدون اسم' : profile.displayName,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Midnight.ink,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.email,
          textDirection: TextDirection.ltr,
          style: TextStyle(color: Midnight.muted, fontSize: 13),
        ),
      ],
    );
  }

  String get _initial => profile.displayName.trim().isEmpty
      ? '?'
      : profile.displayName.trim().substring(0, 1).toUpperCase();
}
