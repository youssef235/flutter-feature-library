import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_identity.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../profile_events.dart';
import '../../profile_strings.dart';
import 'profile_state.dart';

/// Owns the profile feature's state: who is signed in, their profile, and
/// every side effect (loading, saving, event emission). Widgets stay pure.
final class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required ProfileRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const ProfileState());

  ProfileRepository _repository;
  final EventBus _eventBus;

  // The owner's repository, identity and state while a template preview
  // shows a sample customer instead. Null outside a preview.
  ProfileRepository? _ownerRepository;
  UserIdentity? _ownerIdentity;
  ProfileState? _ownerState;

  /// Entry point the feature calls when the host forwards a sign-in.
  UserIdentity? _identity;

  /// Loads again after a failure (the screen's retry button).
  Future<void> retry() async {
    final identity = _identity;
    if (identity != null) await loadFor(identity);
  }

  Future<void> loadFor(UserIdentity identity) async {
    _identity = identity;
    final repository = _repository;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final profile = await repository.fetchProfile(identity.userId);
      if (!identical(repository, _repository)) {
        // A preview opened or closed while this load ran: keep the result
        // for the owner, never show it in the preview.
        if (identical(repository, _ownerRepository)) {
          _ownerState = ProfileState(
            status: ProfileStatus.ready,
            profile: profile,
          );
        }
        return;
      }
      emit(ProfileState(status: ProfileStatus.ready, profile: profile));
    } on Exception catch (error) {
      if (!identical(repository, _repository)) return;
      emit(
        ProfileState(status: ProfileStatus.error, message: _describe(error)),
      );
    }
  }

  /// A template preview opened: show [sample] from [repository] (in memory,
  /// no backend) instead of the signed-in owner, so the owner's real data is
  /// never shown or edited inside a preview.
  Future<void> enterPreview(
    UserIdentity sample,
    ProfileRepository repository,
  ) async {
    if (_ownerRepository == null) {
      _ownerRepository = _repository;
      _ownerIdentity = _identity;
      _ownerState = state;
    }
    _repository = repository;
    await loadFor(sample);
  }

  /// The preview closed: the owner's profile comes back as it was.
  void exitPreview() {
    final owner = _ownerRepository;
    if (owner == null) return;
    _repository = owner;
    _identity = _ownerIdentity;
    final saved = _ownerState;
    _ownerRepository = null;
    _ownerIdentity = null;
    _ownerState = null;
    emit(saved ?? const ProfileState());
  }

  /// Persists an edited profile. Emits [ProfileUpdated] on the shared bus
  /// so the host and other features refresh.
  Future<void> save(UserProfile edited) async {
    final current = state.profile;
    if (current == null) return;
    // User-facing validation lives here in the cubit, not in the widgets
    // and not in the repository (whose ArgumentError is a programmer
    // guard, deliberately not caught as a recoverable Exception).
    if (edited.displayName.trim().isEmpty) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          message: ProfileStrings.forAppLanguage.nameRequired,
        ),
      );
      return;
    }
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final saved = await _repository.updateProfile(edited);
      emit(ProfileState(status: ProfileStatus.ready, profile: saved));
      _eventBus.emit(ProfileUpdated(saved));
    } on Exception catch (error) {
      emit(
        state.copyWith(status: ProfileStatus.error, message: _describe(error)),
      );
    }
  }

  /// Clears everything when the host reports a sign-out, so the next
  /// signed-in user never sees the previous one's data.
  void clear() {
    final owner = _ownerRepository;
    if (owner != null) {
      _repository = owner;
      _ownerRepository = null;
      _ownerIdentity = null;
      _ownerState = null;
    }
    _identity = null;
    emit(const ProfileState());
  }

  String _describe(Exception error) {
    // ApiException messages are already user-safe (Spring error bodies);
    // its toString would leak the status code into the UI.
    if (error is ApiException) return error.message;
    final text = error.toString();
    const prefix = 'Exception: ';
    return text.startsWith(prefix) ? text.substring(prefix.length) : text;
  }

  /// Asks the host to end the session.
  void requestSignOut() => _eventBus.emit(const ProfileSignOutRequested());
}
