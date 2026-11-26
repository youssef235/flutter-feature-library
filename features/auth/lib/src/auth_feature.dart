import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';

import 'auth_controller.dart';
import 'auth_repository.dart';
import 'ui/login_screen.dart';
import 'ui/register_screen.dart';

/// The `auth` feature module: login and registration, ready to drop into
/// any host app.
///
/// Pass a custom [AuthRepository] to connect a real backend; the default
/// [FakeAuthRepository] keeps the feature fully usable offline.
final class AuthFeature extends FeatureModule {
  AuthFeature({AuthRepository? repository})
      : _repository = repository ?? FakeAuthRepository();

  static const String loginRoute = '/auth/login';
  static const String registerRoute = '/auth/register';

  final AuthRepository _repository;
  late final AuthController _controller;

  /// The live controller, available after [init].
  AuthController get controller => _controller;

  @override
  String get id => 'auth';

  @override
  String get title => 'Authentication';

  @override
  String get initialRoute => loginRoute;

  @override
  void init(FeatureContext context) {
    _controller =
        AuthController(repository: _repository, eventBus: context.eventBus);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
        loginRoute: (_) => LoginScreen(controller: _controller),
        registerRoute: (_) => RegisterScreen(controller: _controller),
      };
}
