/// PUBLIC API of the `notifications` feature module.
///
/// This barrel file is the only file host apps (and the contracts of other
/// features) may import from this package. Everything under `src/` is
/// private implementation and can change without notice.
///
/// Compose it like any feature:
///
/// ```dart
/// final notifications = NotificationsFeature(config: NotificationConfig())
///   ..init(featureContext);
/// await notifications.loadFor(userId);
/// MaterialApp(routes: {...notifications.routes});
/// ```
///
/// Incoming contracts (what this feature listens to): none - the host
/// calls [NotificationsFeature.loadFor] when the signed-in user changes.
/// Outgoing contracts (what other features may subscribe to):
///  * [UnreadNotificationsChanged] - the unread count changed; hosts use
///    it for badges on home icons and tabs.
library;

export 'src/notification_config.dart';
export 'src/notifications_strings.dart';
export 'src/notifications_events.dart';
export 'src/notifications_feature.dart';
export 'src/presentation/cubit/notifications_cubit.dart';
export 'src/presentation/cubit/notifications_state.dart';
export 'src/presentation/widgets/send_notification_dialog.dart';
export 'src/presentation/screens/notifications_screen.dart';
export 'src/data/repositories/fake_notifications_repository.dart';
export 'src/data/repositories/spring_boot_notifications_repository.dart';
export 'src/domain/entities/app_notification.dart';
export 'src/domain/entities/push_device.dart';
export 'src/data/dto/push_device_dto.dart';
export 'src/domain/repositories/notifications_repository.dart';
