/// PUBLIC API of the `profile` feature module.
///
/// This barrel file is the only file host apps (and the contracts of other
/// features) may import from this package. Everything under `src/` is
/// private implementation and can change without notice.
///
/// Compose it like any feature:
///
/// ```dart
/// final profile = ProfileFeature()..init(featureContext);
/// MaterialApp(routes: {...profile.routes});
/// ```
///
/// Incoming contracts (what this feature listens to, forwarded by the host
/// because features never import each other):
///  * `ProfileFeature.onUserSignedIn(UserIdentity)` - the auth feature's
///    `UserSignedIn` session, mapped by the host;
///  * `ProfileFeature.onUserSignedOut()` - the auth feature's
///    `UserSignedOut`.
/// Outgoing contracts (what other features may subscribe to):
///  * [ProfileUpdated] - the user saved an edited profile.
library;

export 'src/profile_strings.dart';
export 'src/profile_config.dart';
export 'src/profile_events.dart';
export 'src/profile_feature.dart';
export 'src/domain/entities/user_identity.dart';
export 'src/domain/entities/user_profile.dart';
export 'src/domain/repositories/profile_repository.dart';
export 'src/data/repositories/fake_profile_repository.dart';
export 'src/data/repositories/spring_boot_profile_repository.dart';
export 'src/presentation/cubit/profile_cubit.dart';
export 'src/presentation/cubit/profile_state.dart';
