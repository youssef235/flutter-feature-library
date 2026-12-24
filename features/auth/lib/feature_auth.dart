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

export 'src/auth_config.dart';
export 'src/auth_events.dart';
export 'src/auth_feature.dart';
export 'src/auth_strings.dart';
export 'src/presentation/cubit/auth_cubit.dart';
export 'src/presentation/cubit/auth_state.dart';
export 'src/presentation/screens/forgot_password_screen.dart';
export 'src/data/repositories/fake_auth_repository.dart';
export 'src/data/repositories/spring_boot_auth_repository.dart';
export 'src/domain/digits.dart';
export 'src/domain/entities/auth_session.dart';
export 'src/domain/repositories/auth_repository.dart';
// Only what a host or a test needs from the field widgets: AuthHeading and
// AuthShell keep their platform-side names unambiguous.
export 'src/presentation/widgets/auth_fields.dart'
    show
        AuthErrorBanner,
        AuthIdentifierField,
        AuthPasswordField,
        AuthSubmitButton,
        DialFlagBadge,
        PhoneDigitsFormatter;
export 'src/presentation/widgets/dial_codes.dart'
    show DialCode, dialCodeEntry, dialCodeOf, dialCodes, defaultDialCode;
