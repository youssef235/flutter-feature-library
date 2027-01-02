import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth_events.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';
import '../../auth_strings.dart';

/// Drives the auth screens and publishes the feature's outgoing events.
///
/// A Cubit (not a full Bloc) is enough here: the flow is three request
/// methods with no event-stream transformations.
final class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required EventBus eventBus,
    KeyValueStore? store,
  }) : _repository = repository,
       _eventBus = eventBus,
       _store = store,
       super(const AuthSignedOut());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  /// A failure with no code is the server's own sentence and stays as it came.
  String _failure(AuthException e) => authFailureText(e);



  static const String sessionKey = 'feature_auth.session.v1';

  /// Written before the page leaves for Google and read once when it comes
  /// back, so "we returned with nothing" can be told apart from an ordinary
  /// page load - which must stay silent.
  static const String googleRedirectKey = 'feature_auth.google_redirect.v1';

  final KeyValueStore? _store;

  /// Signs the user back in from the session saved on this device, so a
  /// page reload or app restart does not log them out. Returns false when
  /// there is no saved session or its token has expired.
  Future<bool> restoreSaved() async {
    final raw = _store?.read(sessionKey);
    if (raw == null || raw.isEmpty) return false;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final session = AuthSession(
        userId: j['userId'] as String,
        email: j['email'] as String,
        displayName: j['displayName'] as String,
        token: j['token'] as String,
      );
      if (_isExpired(session.token)) {
        await _store?.delete(sessionKey);
        return false;
      }
      _eventBus.emit(UserSignedIn(session));
      emit(AuthSignedIn(session));
      return true;
    } catch (_) {
      await _store?.delete(sessionKey);
      return false;
    }
  }

  /// JWT `exp` check; tokens that are not JWTs are treated as valid.
  static bool _isExpired(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return false;
    try {
      final payload =
          jsonDecode(
                utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
              )
              as Map;
      final exp = payload['exp'];
      if (exp is! int) return false;
      return DateTime.now().millisecondsSinceEpoch ~/ 1000 >= exp - 60;
    } catch (_) {
      return false;
    }
  }

  Future<void> _remember(AuthSession s) async {
    await _store?.write(
      sessionKey,
      jsonEncode({
        'userId': s.userId,
        'email': s.email,
        'displayName': s.displayName,
        'token': s.token,
      }),
    );
  }

  final AuthRepository _repository;
  final EventBus _eventBus;

  Future<void> signIn(String identifier, String password) => _submit(
    () => _repository.signIn(identifier: identifier, password: password),
  );

  /// The Google door: the page has already got an ID token from Firebase, and
  /// the backend verifies it and answers with the same session as [signIn].
  Future<void> signInWithGoogleIdToken(String idToken) =>
      _submit(() => _repository.signInWithGoogleIdToken(idToken));

  Future<void> register(
    String displayName,
    String identifier,
    String password,
  ) => _submit(
    () => _repository.register(
      displayName: displayName,
      identifier: identifier,
      password: password,
    ),
  );

  /// Remembers that this browser is on its way to Google.
  Future<void> markGoogleRedirectPending() async {
    await _store?.write(googleRedirectKey, DateTime.now().toUtc().toIso8601String());
  }

  /// True exactly once, on the load that came back from Google.
  Future<bool> takeGoogleRedirectPending() async {
    final raw = _store?.read(googleRedirectKey);
    if (raw == null || raw.isEmpty) return false;
    await _store?.delete(googleRedirectKey);
    return true;
  }

  /// Clears the marker without acting on it (a popup finished instead).
  Future<void> clearGoogleRedirectPending() => _store?.delete(googleRedirectKey) ?? Future<void>.value();

  /// [message] is shown on the sign-in screen, e.g. when the session expired.
  Future<void> signOut({String? message}) async {
    await _repository.signOut();
    await _store?.delete(sessionKey);
    _eventBus.emit(const UserSignedOut());
    emit(AuthSignedOut(errorMessage: message));
  }

  Future<void> _submit(Future<dynamic> Function() action) async {
    emit(const AuthSubmitting());
    try {
      final session = await action();
      if (session is AuthSession) await _remember(session);
      _eventBus.emit(UserSignedIn(session));
      emit(AuthSignedIn(session));
    } on AuthException catch (e) {
      _eventBus.emit(AuthFailed(_failure(e)));
      emit(AuthSignedOut(errorMessage: _failure(e)));
    }
  }
}
