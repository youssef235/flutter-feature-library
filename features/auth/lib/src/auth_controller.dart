import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

import 'auth_events.dart';
import 'auth_repository.dart';
import 'auth_session.dart';

enum AuthStatus { signedOut, submitting, signedIn }

/// Drives the auth screens and publishes the feature's outgoing events.
final class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository repository,
    required EventBus eventBus,
  })  : _repository = repository,
        _eventBus = eventBus;

  final AuthRepository _repository;
  final EventBus _eventBus;

  AuthStatus status = AuthStatus.signedOut;
  AuthSession? session;
  String? errorMessage;

  Future<bool> signIn(String email, String password) =>
      _run(() => _repository.signIn(email: email, password: password));

  Future<bool> register(String displayName, String email, String password) =>
      _run(() => _repository.register(
          displayName: displayName, email: email, password: password));

  Future<void> signOut() async {
    await _repository.signOut();
    session = null;
    status = AuthStatus.signedOut;
    _eventBus.emit(const UserSignedOut());
    notifyListeners();
  }

  Future<bool> _run(Future<AuthSession> Function() action) async {
    status = AuthStatus.submitting;
    errorMessage = null;
    notifyListeners();
    try {
      session = await action();
      status = AuthStatus.signedIn;
      _eventBus.emit(UserSignedIn(session!));
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      status = AuthStatus.signedOut;
      errorMessage = e.message;
      _eventBus.emit(AuthFailed(e.message));
      notifyListeners();
      return false;
    }
  }
}
