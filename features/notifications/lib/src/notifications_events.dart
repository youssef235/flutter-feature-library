import 'package:app_core/app_core.dart';

/// Emitted whenever the unread count changes (after a load or a
/// mark-all-read). Hosts use it for badges on home icons and tabs.
final class UnreadNotificationsChanged extends AppEvent {
  const UnreadNotificationsChanged(this.count);
  final int count;
}
