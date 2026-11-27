import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile_feature.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/profile_header.dart';

/// Read-only profile view. Pure UI (standing rule 12): renders
/// [ProfileState] and forwards taps - no logic, no data access.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          switch (state.status) {
            case ProfileStatus.initial:
            case ProfileStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case ProfileStatus.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(state.message ?? 'حدث خطأ، حاول مرة أخرى'),
                ),
              );
            case ProfileStatus.ready:
            case ProfileStatus.saving:
              final profile = state.profile;
              if (profile == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  ProfileHeader(profile: profile),
                  const SizedBox(height: AppSpacing.lg),
                  if (profile.phone != null && profile.phone!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: const Text('رقم الهاتف'),
                      subtitle: Text(profile.phone!),
                    ),
                  if (profile.bio != null && profile.bio!.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.notes),
                      title: const Text('نبذة'),
                      subtitle: Text(profile.bio!),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: state.status == ProfileStatus.saving
                        ? null
                        : () => Navigator.of(
                            context,
                          ).pushNamed(ProfileFeature.editProfileRoute),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل الملف الشخصي'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    key: const Key('profile_sign_out'),
                    onPressed: () =>
                        context.read<ProfileCubit>().requestSignOut(),
                    icon: const Icon(Icons.logout),
                    label: const Text('تسجيل الخروج'),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}
