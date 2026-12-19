import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'data/repositories/fake_profile_repository.dart';
import 'profile_config.dart';
import 'domain/entities/user_identity.dart';
import 'domain/repositories/profile_repository.dart';
import 'presentation/cubit/profile_cubit.dart';
import 'presentation/screens/edit_profile_screen.dart';
import 'presentation/screens/profile_screen.dart';

/// The `profile` feature module: view and edit the signed-in user's
/// profile, ready to drop into any host app.
///
/// Inject [SpringBootProfileRepository] to run against the platform
/// backend; the default [FakeProfileRepository] keeps the feature fully
/// usable offline.
final class ProfileFeature extends FeatureModule {
  ProfileFeature({
    ProfileRepository? repository,
    this.config = const ProfileConfig(),
  }) : _repositoryOverride = repository;

  /// What the owner lets a customer edit (the manifest's `editable_fields`).
  final ProfileConfig config;

  /// Rendered under the profile's own actions. A host whose template gives
  /// orders, settings and notifications no tab of their own sets this, so the
  /// account screen stays the way to reach them. Null when they have a tab.
  static WidgetBuilder? footerBuilder;

  static const String profileRoute = '/profile';
  static const String editProfileRoute = '/profile/edit';

  final ProfileRepository? _repositoryOverride;
  late final ProfileRepository _repository;
  late final ProfileCubit _cubit;

  /// The live cubit, available after [init].
  ProfileCubit get cubit => _cubit;

  @override
  String get id => 'profile';

  @override
  String get title => 'Profile';

  @override
  String get initialRoute => profileRoute;

  @override
  void init(FeatureContext context) {
    _repository =
        _repositoryOverride ?? FakeProfileRepository(store: context.storage);
    _cubit = ProfileCubit(repository: _repository, eventBus: context.eventBus);
  }

  /// Incoming contract: the host calls this when its auth feature emits
  /// `UserSignedIn` (features never import each other, so the host maps the
  /// session onto [UserIdentity] and forwards it here).
  void onUserSignedIn(UserIdentity identity) {
    final repository = _repository;
    // Not a promotion: the demo store is a sibling interface, not a subtype,
    // so the cast is spelled out.
    if (repository case final SeededProfileRepository seeded) {
      seeded.registerIdentity(identity);
    }
    _cubit.loadFor(identity);
  }

  /// Incoming contract: the host calls this when its auth feature emits
  /// `UserSignedOut`.
  void onUserSignedOut() {
    _cubit.clear();
  }

  /// Incoming contract: the host calls this while a preview is open. The
  /// profile shows [sample] — the app's own preview customer — and an edit
  /// goes to the app's server exactly as it does in the shipped app. A
  /// preview that keeps an edit in memory tells the owner his profile saves
  /// when it does not.
  void enterPreview(UserIdentity sample) {
    final repository = _repository;
    if (repository case final SeededProfileRepository seeded) {
      seeded.registerIdentity(sample);
    }
    _cubit.enterPreview(sample, repository);
  }

  /// Incoming contract: the preview closed, the owner's profile returns.
  void exitPreview() => _cubit.exitPreview();

  @override
  Map<String, WidgetBuilder> get routes => {
    profileRoute: (_) =>
        BlocProvider.value(value: _cubit, child: const ProfileScreen()),
    editProfileRoute: (_) =>
        BlocProvider.value(
          value: _cubit,
          child: EditProfileScreen(config: config),
        ),
  };
}
