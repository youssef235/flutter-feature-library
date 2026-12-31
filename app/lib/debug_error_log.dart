import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Where the app is, so a debug error can say where it happened.
///
/// A release build swallows an error thrown by a route builder or a tap
/// handler: the screen stays exactly as it was and nothing says why. That is
/// how a dead control looked for a day (30 Dec 2026). In debug the same
/// failure now goes to the console with the route it happened on.
class RouteWatch extends NavigatorObserver {
  static String? current;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    current = _nameOf(route) ?? current;
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    current = _nameOf(previousRoute) ?? current;
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    current = _nameOf(newRoute) ?? current;
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  static String? _nameOf(Route<dynamic>? route) {
    final name = route?.settings.name;
    return name == null || name.isEmpty ? null : name;
  }
}

/// Sends every error the framework catches, and every error nobody caught, to
/// the console with the route it happened on. Debug only: in release the
/// handlers are left exactly as they were.
void installDebugErrorLog() {
  if (!kDebugMode) return;
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    debugPrint(
      '[benaa] error on ${RouteWatch.current ?? 'no route'}: '
      '${details.exceptionAsString()}',
    );
    previous?.call(details);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    debugPrint('[benaa] uncaught on ${RouteWatch.current ?? 'no route'}: $error');
    // False keeps the error visible to the rest of the handlers, as before.
    return false;
  };
}
