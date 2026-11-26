import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

/// Edit form for the signed-in user's profile. Pure UI (rule 12): field
/// contents go straight to `ProfileCubit.save`; validation is limited to
/// what the form itself needs (a name must exist to render).
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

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
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: BlocConsumer<ProfileCubit, ProfileState>(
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
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                TextFormField(
                  key: const Key('profile_name_field'),
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Display name'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Name is required'
                          : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('profile_phone_field'),
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('profile_bio_field'),
                  controller: _bioController,
                  decoration: const InputDecoration(labelText: 'Bio'),
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (state.status == ProfileStatus.error &&
                    state.message != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text(state.message!),
                  ),
                FilledButton(
                  onPressed: state.status == ProfileStatus.saving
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
                  child: Text(state.status == ProfileStatus.saving
                      ? 'Saving...'
                      : 'Save'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
