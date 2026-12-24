import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile_feature.dart';
import '../../profile_strings.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/profile_header.dart';

/// The account screen in the Atelier language: a hairline header, hairline
/// rows, one accent action. Pure UI (standing rule 12): renders [ProfileState]
/// and forwards taps.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.footer, this.strings});

  /// Null reads the app's own language at build time.
  final ProfileStrings? strings;

  /// Rendered after the profile's own actions. The host uses it to keep the
  /// destinations that have no tab (orders, settings, notifications...) one tap
  /// away from the account tab. Null in a host that gives them their own tab.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? ProfileStrings.forAppLanguage;
    final tint = MidnightTint.app;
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
                    s.title,
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
            else
              MidnightAppBar(title: s.title),
            Expanded(
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  final rows =
                      footer ?? ProfileFeature.footerBuilder?.call(context);
                  switch (state.status) {
                    case ProfileStatus.initial:
                    case ProfileStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case ProfileStatus.error:
                      if (state.profile == null) {
                        return ErrorRetry(
                          message: state.message ?? s.error,
                          onRetry: () => context.read<ProfileCubit>().retry(),
                        );
                      }
                      return _Body(state: state, footer: rows, s: s);
                    case ProfileStatus.ready:
                    case ProfileStatus.saving:
                      if (state.profile == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _Body(state: state, footer: rows, s: s);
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
  const _Body({required this.state, this.footer, this.s});

  final ProfileState state;
  final Widget? footer;

  /// Null reads the app's own language.
  final ProfileStrings? s;

  @override
  Widget build(BuildContext context) {
    final s = this.s ?? ProfileStrings.forAppLanguage;
    final profile = state.profile!;
    final hasPhone = profile.phone != null && profile.phone!.isNotEmpty;
    final hasBio = profile.bio != null && profile.bio!.isNotEmpty;
    void edit() =>
        Navigator.of(context).pushNamed(ProfileFeature.editProfileRoute);
    return ListView(
      padding: AppFrameInsets.list(context, maxWidth: 720, top: 0),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          child: ProfileHeader(profile: profile),
        ),
        Divider(height: 1, thickness: 1, color: Midnight.line),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _InfoRow(
                s: s,
                icon: Icons.phone_outlined,
                label: s.phone,
                addLabel: s.addPhone,
                value: hasPhone ? profile.phone! : null,
                emptyHint: s.noPhoneYet,
                onAdd: edit,
              ),
              Divider(height: 1, thickness: 1, color: Midnight.line),
              _InfoRow(
                s: s,
                icon: Icons.notes_rounded,
                label: s.bio,
                addLabel: s.addBio,
                value: hasBio ? profile.bio! : null,
                emptyHint: s.noBioYet,
                onAdd: edit,
              ),
              Divider(height: 1, thickness: 1, color: Midnight.line),
            ],
          ),
        ),
        if (state.status == ProfileStatus.error && state.message != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Text(
              state.message!,
              style: TextStyle(color: Midnight.danger, fontSize: 12.5),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: _Action(
            key: const Key('profile_edit'),
            label: s.editProfile,
            icon: Icons.edit_outlined,
            primary: true,
            onTap: state.status == ProfileStatus.saving ? null : edit,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: _Action(
            key: const Key('profile_sign_out'),
            label: s.signOut,
            icon: Icons.logout,
            primary: false,
            onTap: () => context.read<ProfileCubit>().requestSignOut(),
          ),
        ),
        if (footer != null) ...[
          const SizedBox(height: 24),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: footer,
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

/// One accent action and one quiet one: a flat fill, square-ish edges, no
/// gradient and no shadow.
class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? Midnight.bg : Midnight.ink;
    return Material(
      color: primary ? Midnight.action : Colors.transparent,
      borderRadius: BorderRadius.circular(2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            border: primary ? null : Border.all(color: Midnight.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
              Text(label, style: MidnightType.bodyStrong.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    this.s,
    required this.icon,
    required this.label,
    required this.addLabel,
    required this.value,
    required this.emptyHint,
    required this.onAdd,
  });

  /// Null reads the app's own language.
  final ProfileStrings? s;
  final IconData icon;
  final String label;

  /// What a screen reader says for the add button. Two rows each carried a
  /// bare «أضف», so a reader heard the same word twice and could not tell the
  /// phone from the bio.
  final String addLabel;

  final String? value;
  final String emptyHint;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Midnight.muted),
          const SizedBox(width: 12),
          Expanded(
            // One node per row. On the live app the whole block was read as a
            // single button with every row glued together, so a screen reader
            // could not tell the phone row from the bio row.
            child: Semantics(
              container: true,
              label: '$label: ${value ?? emptyHint}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value ?? emptyHint,
                    style: MidnightType.body.copyWith(
                      color: value == null ? Midnight.muted : Midnight.ink,
                      fontWeight: value == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (value == null)
            Semantics(
              button: true,
              label: addLabel,
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onAdd,
                child: Text(
                  (s ?? ProfileStrings.forAppLanguage).add,
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.action,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
