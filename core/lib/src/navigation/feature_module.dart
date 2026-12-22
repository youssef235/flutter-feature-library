import 'package:flutter/widgets.dart';

import '../events/event_bus.dart';
import '../networking/api_client.dart';
import '../storage/key_value_store.dart';

/// Services the host app hands to every feature module at startup.
///
/// This is the only channel through which a feature reaches shared
/// capabilities - it never constructs its own bus, store or client.
final class FeatureContext {
  const FeatureContext({
    required this.eventBus,
    required this.storage,
    this.apiClient,
  });

  final EventBus eventBus;
  final KeyValueStore storage;
  final ApiClient? apiClient;
}

/// A feature whose home links to the profile screen, and that has to know
/// whether the app it is composed into carries one. The host sets it from the
/// composition it built: measured live, a bookings app without the profile
/// feature showed an avatar labelled «حسابي» whose press did nothing.
///
/// It lives in app_core so a host can set it without importing the feature:
/// a generated app only depends on the features it composes.
abstract interface class ProfileAwareFeature {
  set profileEnabled(bool value);
}

/// The composability contract every feature package implements exactly once.
///
/// A host app composes features with three calls:
///
/// ```dart
/// final auth = AuthFeature()..init(context);
/// MaterialApp(routes: {...auth.routes}, initialRoute: auth.initialRoute);
/// ```
///
/// Rules enforced by code review today, by tooling later:
///  * a feature imports `app_core` only, never another feature package;
///  * anything a feature exposes lives in its single public barrel file;
///  * cross-feature communication goes through [EventBus] events or the
///    routes declared here - never direct imports.
abstract class FeatureModule {
  /// Stable identifier, e.g. `auth`.
  String get id;

  /// Human-readable name for feature pickers and debug UIs.
  String get title;

  /// Every route the feature contributes, keyed by path.
  Map<String, WidgetBuilder> get routes;

  /// Where the host should send the user when this feature is the entry
  /// point.
  String get initialRoute;

  /// Wires the feature to shared services. Called once by the host before
  /// [routes] are used.
  void init(FeatureContext context);
}
