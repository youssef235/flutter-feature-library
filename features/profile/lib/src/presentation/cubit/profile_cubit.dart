import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_identity.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../profile_events.dart';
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

  final ProfileRepository _repository;
  final EventBus _eventBus;

  /// Entry point the feature calls when the host forwards a sign-in.
  UserIdentity? _identity;

  /// Loads again after a failure (the screen's retry button).
  Future<void> retry() async {
    final identity = _identity;
    if (identity != null) await loadFor(identity);
  }

  Future<void> loadFor(UserIdentity identity) async {
    _identity = identity;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final profile = await _repository.fetchProfile(identity.userId);
      emit(ProfileState(status: ProfileStatus.ready, profile: profile));
    } on Exception catch (error) {
      emit(
        ProfileState(status: ProfileStatus.error, message: _describe(error)),
      );
    }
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
          message: 'Name is required',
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
    _identity = null;
    emit(const ProfileState());
  }

  String _describe(Exception error) {
    final text = error.toString();
    // ApiException messages are already user-safe (Spring error bodies).
    const prefix = 'Exception: ';
    return text.startsWith(prefix) ? text.substring(prefix.length) : text;
  }

  /// Asks the host to end the session.
  void requestSignOut() => _eventBus.emit(const ProfileSignOutRequested());
}
