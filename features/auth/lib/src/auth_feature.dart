import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_config.dart';
import 'domain/repositories/auth_repository.dart';
import 'data/repositories/fake_auth_repository.dart';
import 'presentation/cubit/auth_cubit.dart';
import 'presentation/screens/forgot_password_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';

/// The `auth` feature module: login and registration, ready to drop into
/// any host app.
///
/// Inject [SpringBootAuthRepository] to run against the platform backend;
/// the default [FakeAuthRepository] keeps the feature fully usable offline.
///
/// Mount-time behavior is set through [AuthConfig] (rule 9): identifier
/// mode and the social-login section, never by editing feature code.
final class AuthFeature extends FeatureModule {
  AuthFeature({AuthRepository? repository, this.config = const AuthConfig()})
    : _repositoryOverride = repository;

  static const String loginRoute = '/auth/login';
  static const String registerRoute = '/auth/register';

  /// The customer's password reset, when the owner hands out the code from
  /// the dashboard. Lives on the app's own auth base path.
  static const String forgotRoute = '/auth/forgot';

  /// The mounted configuration; defaults match module.yaml.
  final AuthConfig config;

  final AuthRepository? _repositoryOverride;
  late final AuthRepository _repository;
  late final AuthCubit _cubit;

  /// The live cubit, available after [init].
  AuthCubit get cubit => _cubit;

  /// Restores the session saved on this device (host calls it once its
  /// event listeners are in place). False when nobody was signed in.
  Future<bool> restoreSavedSession() => _cubit.restoreSaved();

  @override
  String get id => 'auth';

  @override
  String get title => 'Authentication';

  @override
  String get initialRoute => loginRoute;

  @override
  void init(FeatureContext context) {
    // Without an override, the app repository persists accounts into the
    // host-provided storage so they survive restarts and page reloads.
    _repository =
        _repositoryOverride ?? FakeAuthRepository(store: context.storage);
    _cubit = AuthCubit(
      repository: _repository,
      eventBus: context.eventBus,
      store: context.storage,
    );
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    loginRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: LoginScreen(config: config),
    ),
    registerRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: RegisterScreen(config: config),
    ),
    forgotRoute: (_) =>
        ForgotPasswordScreen(repository: _repository, config: config),
  };
}
