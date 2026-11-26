import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth_events.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Drives the auth screens and publishes the feature's outgoing events.
///
/// A Cubit (not a full Bloc) is enough here: the flow is three request
/// methods with no event-stream transformations.
final class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required EventBus eventBus,
  })  : _repository = repository,
        _eventBus = eventBus,
        super(const AuthSignedOut());

  final AuthRepository _repository;
  final EventBus _eventBus;

  Future<void> signIn(String email, String password) =>
      _submit(() => _repository.signIn(email: email, password: password));

  Future<void> register(String displayName, String email, String password) =>
      _submit(() => _repository.register(
          displayName: displayName, email: email, password: password));

  Future<void> signOut() async {
    await _repository.signOut();
    _eventBus.emit(const UserSignedOut());
    emit(const AuthSignedOut());
  }

  Future<void> _submit(Future<dynamic> Function() action) async {
    emit(const AuthSubmitting());
    try {
      final session = await action();
      _eventBus.emit(UserSignedIn(session));
      emit(AuthSignedIn(session));
    } on AuthException catch (e) {
      _eventBus.emit(AuthFailed(e.message));
      emit(AuthSignedOut(errorMessage: e.message));
    }
  }
}
