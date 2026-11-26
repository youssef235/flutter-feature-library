/// One entry in the user's notification inbox.
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  AppNotification markRead() => AppNotification(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: true,
      );

  @override
  bool operator ==(Object other) =>
      other is AppNotification &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.createdAt == createdAt &&
      other.isRead == isRead;

  @override
  int get hashCode => Object.hash(id, title, body, createdAt, isRead);
}
