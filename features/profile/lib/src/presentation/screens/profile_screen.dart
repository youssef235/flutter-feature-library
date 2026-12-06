import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile_feature.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/profile_header.dart';

/// Read-only profile view in the platform's design language. Pure UI
/// (standing rule 12): renders [ProfileState] and forwards taps.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.footer});

  /// Rendered after the profile's own actions. The host uses it to keep the
  /// destinations that have no tab (orders, settings, notifications...) one tap
  /// away from the account tab. Null in a host that gives them their own tab.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.platform;
    final embedded = EmbeddedInShell.of(context);
    return MidnightScaffold(
      tint: tint,
      child: SafeArea(
        child: Column(
          children: [
            if (embedded)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Text(
                    'الملف الشخصي',
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
            else
              const MidnightAppBar(title: 'الملف الشخصي'),
            Expanded(
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  switch (state.status) {
                    case ProfileStatus.initial:
                    case ProfileStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case ProfileStatus.error:
                      if (state.profile == null) {
                        return ErrorRetry(
                          message: state.message ?? 'حصل خطأ. جرّب مرة تانية.',
                          onRetry: () => context.read<ProfileCubit>().retry(),
                        );
                      }
                      return _Body(
                        state: state,
                        tint: tint,
                        footer:
                            footer ??
                            ProfileFeature.footerBuilder?.call(context),
                      );
                    case ProfileStatus.ready:
                    case ProfileStatus.saving:
                      if (state.profile == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _Body(state: state, tint: tint);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.tint, this.footer});

  final ProfileState state;
  final MidnightTint tint;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final profile = state.profile!;
    final hasPhone = profile.phone != null && profile.phone!.isNotEmpty;
    final hasBio = profile.bio != null && profile.bio!.isNotEmpty;
    void edit() =>
        Navigator.of(context).pushNamed(ProfileFeature.editProfileRoute);
    return ListView(
      padding: AppFrameInsets.list(context, maxWidth: 720, top: 4),
      children: [
        GlassCard(
          radius: 22,
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 22),
          child: ProfileHeader(profile: profile),
        ),
        const SizedBox(height: 14),
        GlassCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'رقم الهاتف',
                value: hasPhone ? profile.phone! : null,
                emptyHint: 'لم تضف رقم هاتف بعد',
                onAdd: edit,
              ),
              Divider(height: 1, color: Midnight.line),
              _InfoRow(
                icon: Icons.notes_rounded,
                label: 'نبذة',
                value: hasBio ? profile.bio! : null,
                emptyHint: 'لم تكتب نبذة بعد',
                onAdd: edit,
              ),
            ],
          ),
        ),
        if (state.status == ProfileStatus.error && state.message != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              state.message!,
              style: const TextStyle(
                color: SemanticColors.danger,
                fontSize: 12.5,
              ),
            ),
          ),
        const SizedBox(height: 18),
        GradientButton(
          key: const Key('profile_edit'),
          tint: tint,
          icon: Icons.edit_outlined,
          label: 'تعديل الملف الشخصي',
          onPressed: state.status == ProfileStatus.saving ? null : edit,
        ),
        const SizedBox(height: 10),
        GradientButton(
          key: const Key('profile_sign_out'),
          ghost: true,
          icon: Icons.logout,
          label: 'تسجيل الخروج',
          onPressed: () => context.read<ProfileCubit>().requestSignOut(),
        ),
        if (footer != null) ...[const SizedBox(height: 18), footer!],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.emptyHint,
    required this.onAdd,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String emptyHint;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Midnight.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Midnight.muted, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  value ?? emptyHint,
                  style: TextStyle(
                    color: value == null ? Midnight.muted : Midnight.ink,
                    fontSize: 14.5,
                    fontWeight: value == null
                        ? FontWeight.w500
                        : FontWeight.w700,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          if (value == null)
            GestureDetector(
              onTap: onAdd,
              child: Text(
                'أضف',
                style: TextStyle(
                  color: MidnightTint.platform.acc,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
