import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile_config.dart';

import '../../profile_strings.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

/// Edit form for the signed-in user's profile, in the Atelier language: fields
/// sit on the page between hairlines, and one accent action saves. Pure UI
/// (rule 12): field contents go straight to `ProfileCubit.save`; validation is
/// limited to what the form itself needs (a name must exist to render).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    this.config = const ProfileConfig(),
    this.strings,
  });

  /// Which fields this app lets a customer change.
  final ProfileConfig config;

  /// Null reads the app's own language at build time.
  final ProfileStrings? strings;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>().state.profile;
    _nameController = TextEditingController(text: profile?.displayName ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _bioController = TextEditingController(text: profile?.bio ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(
              title:
                  (widget.strings ?? ProfileStrings.forAppLanguage).editTitle,
            ),
            Expanded(child: _form()),
          ],
        ),
      ),
    );
  }

  Widget _form() {
    final t = widget.strings ?? ProfileStrings.forAppLanguage;
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.ready) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final saving = state.status == ProfileStatus.saving;
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              _Field(
                fieldKey: const Key('profile_name_field'),
                controller: _nameController,
                label: t.name,
                hint: t.nameHint,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? t.nameRequired
                    : null,
              ),
              if (widget.config.editableFields != EditableFields.nameOnly) ...[
                Divider(height: 1, thickness: 1, color: Midnight.line),
                _Field(
                  fieldKey: const Key('profile_phone_field'),
                  controller: _phoneController,
                  label: t.phone,
                  hint: t.phoneHint,
                  keyboardType: TextInputType.phone,
                ),
              ],
              if (widget.config.editableFields == EditableFields.full) ...[
                Divider(height: 1, thickness: 1, color: Midnight.line),
                _Field(
                  fieldKey: const Key('profile_bio_field'),
                  controller: _bioController,
                  label: t.bio,
                  hint: t.bioHint,
                  maxLines: 3,
                ),
              ],
              Divider(height: 1, thickness: 1, color: Midnight.line),
              if (state.status == ProfileStatus.error && state.message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    state.message!,
                    style: TextStyle(color: Midnight.danger, fontSize: 12.5),
                  ),
                ),
              const SizedBox(height: 26),
              Material(
                color: Midnight.action,
                borderRadius: BorderRadius.circular(2),
                child: InkWell(
                  key: const Key('profile_save'),
                  borderRadius: BorderRadius.circular(2),
                  onTap: saving
                      ? null
                      : () {
                          if (!_formKey.currentState!.validate()) return;
                          context.read<ProfileCubit>().save(
                            profile.copyWith(
                              displayName: _nameController.text.trim(),
                              phone: _phoneController.text.trim(),
                              bio: _bioController.text.trim(),
                            ),
                          );
                        },
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    child: saving
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Midnight.bg,
                              ),
                            ),
                          )
                        : Text(
                            t.save,
                            style: MidnightType.bodyStrong.copyWith(
                              color: Midnight.bg,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A field with no box: the label above the line, the value on it.
class _Field extends StatelessWidget {
  const _Field({
    required this.fieldKey,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            label,
            style: MidnightType.label.copyWith(color: Midnight.muted),
          ),
        ),
        TextFormField(
          key: fieldKey,
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: MidnightType.body.copyWith(color: Midnight.ink),
          cursorColor: Midnight.action,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: MidnightType.body.copyWith(
              color: Midnight.muted.withValues(alpha: 0.62),
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.only(top: 6, bottom: 14),
          ),
        ),
      ],
    );
  }
}
