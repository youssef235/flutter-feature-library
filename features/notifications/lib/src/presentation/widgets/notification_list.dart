import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/app_notification.dart';
import '../../notifications_strings.dart';

/// Relative time in the app's own language: «قبل ٥ د / قبل ٣ س / أمس» in
/// Arabic, «5 min ago / 3 h ago / Yesterday» in English.
String relativeTimeAr(
  DateTime createdAt,
  DateTime now, [
  NotificationsStrings? strings,
]) {
  final t = strings ?? NotificationsStrings.forAppLanguage;
  final difference = now.difference(createdAt);
  if (difference.inMinutes < 1) return t.now;
  if (difference.inMinutes < 60) return t.minutesAgo('${difference.inMinutes}');
  if (difference.inHours < 24 && createdAt.day == now.day) {
    return t.hoursAgo('${difference.inHours}');
  }
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  if (createdAt.year == yesterday.year &&
      createdAt.month == yesterday.month &&
      createdAt.day == yesterday.day) {
    return t.yesterday;
  }
  return '${createdAt.year}/${createdAt.month}/${createdAt.day}';
}

/// One day section's label: اليوم / أمس / the date, in the app's language.
String dayLabelAr(DateTime day, DateTime now, [NotificationsStrings? strings]) {
  final t = strings ?? NotificationsStrings.forAppLanguage;
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(day.year, day.month, day.day);
  if (date == today) return t.today;
  if (date == today.subtract(const Duration(days: 1))) return t.yesterday;
  return '${date.year}/${date.month}/${date.day}';
}

/// Groups a newest-first inbox into day sections, preserving order.
List<({String label, List<AppNotification> items})> groupByDay(
  List<AppNotification> items,
  DateTime now, [
  NotificationsStrings? strings,
]) {
  final sections = <({String label, List<AppNotification> items})>[];
  final indexByLabel = <String, int>{};
  for (final item in items) {
    final label = dayLabelAr(item.createdAt, now, strings);
    final index = indexByLabel[label];
    if (index == null) {
      indexByLabel[label] = sections.length;
      sections.add((label: label, items: [item]));
    } else {
      sections[index].items.add(item);
    }
  }
  return sections;
}

/// One inbox row: unread dot, title, body, relative time. Pure UI
/// (rule 12); tap handling belongs to the screen.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, this.strings});

  final AppNotification notification;

  /// Null reads the app's own language.
  final NotificationsStrings? strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(
              Icons.circle,
              key: Key('notification.unread.${notification.id}'),
              size: 8,
              color: notification.isRead
                  ? Midnight.muted.withValues(alpha: 0.2)
                  : Midnight.action,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppMoney.serverText(notification.title),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: notification.isRead
                        ? FontWeight.normal
                        : FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppMoney.serverText(notification.body),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Midnight.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  relativeTimeAr(
                    notification.createdAt,
                    DateTime.now(),
                    strings,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Midnight.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
