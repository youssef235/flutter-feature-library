/// PUBLIC API of the `auth` feature module.
///
/// This barrel file is the only file host apps (and the contracts of other
/// features) may import from this package. Everything under `src/` is
/// private implementation and can change without notice.
///
/// Compose it like any feature:
///
/// ```dart
/// final auth = AuthFeature()..init(featureContext);
/// MaterialApp(routes: {...auth.routes}, initialRoute: auth.initialRoute);
/// ```
///
/// Incoming contracts (what this feature listens to): none yet.
/// Outgoing contracts (what other features may subscribe to):
///  * [UserSignedIn] - a login or registration completed;
///  * [UserSignedOut] - the active session ended;
///  * [AuthFailed] - an auth attempt failed (for logging / analytics).
library;

export 'src/auth_events.dart';
export 'src/auth_feature.dart';
export 'src/data/auth_repository.dart';
export 'src/data/fake_auth_repository.dart';
export 'src/data/models/auth_session.dart';
export 'src/data/spring_boot_auth_repository.dart';
