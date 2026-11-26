import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user_profile.dart';

/// Avatar + name + email header. Pure presentation: receives an entity,
/// renders it, knows nothing about where it came from.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        CircleAvatar(
          key: const Key('profile_avatar'),
          radius: 40,
          backgroundColor: colors.primaryContainer,
          child: Text(
            _initial,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(color: colors.onPrimaryContainer),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          profile.displayName.isEmpty ? 'Unnamed user' : profile.displayName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          profile.email,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  String get _initial => profile.displayName.trim().isEmpty
      ? '?'
      : profile.displayName.trim().substring(0, 1).toUpperCase();
}
