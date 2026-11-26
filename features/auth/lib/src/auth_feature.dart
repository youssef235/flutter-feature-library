import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'domain/repositories/auth_repository.dart';
import 'data/repositories/fake_auth_repository.dart';
import 'presentation/cubit/auth_cubit.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';

/// The `auth` feature module: login and registration, ready to drop into
/// any host app.
///
/// Inject [SpringBootAuthRepository] to run against the platform backend;
/// the default [FakeAuthRepository] keeps the feature fully usable offline.
final class AuthFeature extends FeatureModule {
  AuthFeature({AuthRepository? repository})
      : _repositoryOverride = repository;

  static const String loginRoute = '/auth/login';
  static const String registerRoute = '/auth/register';

  final AuthRepository? _repositoryOverride;
  late final AuthRepository _repository;
  late final AuthCubit _cubit;

  /// The live cubit, available after [init].
  AuthCubit get cubit => _cubit;

  @override
  String get id => 'auth';

  @override
  String get title => 'Authentication';

  @override
  String get initialRoute => loginRoute;

  @override
  void init(FeatureContext context) {
    // Without an override, the demo repository persists accounts into the
    // host-provided storage so they survive restarts and page reloads.
    _repository = _repositoryOverride ??
        FakeAuthRepository(store: context.storage);
    _cubit = AuthCubit(repository: _repository, eventBus: context.eventBus);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
        loginRoute: (_) => BlocProvider.value(
            value: _cubit, child: const LoginScreen()),
        registerRoute: (_) => BlocProvider.value(
            value: _cubit, child: const RegisterScreen()),
      };
}
