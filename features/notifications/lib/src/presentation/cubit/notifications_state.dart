import '../../domain/entities/app_notification.dart';

/// Lifecycle of the notifications screen's data.
enum NotificationsStatus { initial, loading, ready, error }

/// Everything the presentation layer renders. Widgets read this state and
/// forward user events back to the cubit - nothing else (standing rule 12).
final class NotificationsState {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.message,
  });

  final NotificationsStatus status;

  /// Newest first.
  final List<AppNotification> items;

  /// User-safe error text when [status] is [NotificationsStatus.error].
  final String? message;

  int get unreadCount => items.where((item) => !item.isRead).length;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    String? message,
  }) =>
      NotificationsState(
        status: status ?? this.status,
        items: items ?? this.items,
        message: message,
      );
}
