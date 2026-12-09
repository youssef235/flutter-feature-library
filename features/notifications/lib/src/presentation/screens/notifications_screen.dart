import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../notification_config.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';
import '../widgets/notification_list.dart';

/// The notification inbox, Arabic-first RTL per the platform's audience
/// and the design (shared-core/core-7): day-grouped entries, unread dots,
/// relative times, and a "قراءة الكل" action when the mounted
/// [NotificationConfig] enables it and unread entries exist.
///
/// Pure UI (rule 12): renders [NotificationsState] and forwards taps to
/// the cubit.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    this.config = const NotificationConfig(),
  });

  final NotificationConfig config;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإشعارات'),
          centerTitle: true,
          // Flutter's own back button names itself «Back» in English, in an
          // app that speaks Arabic.
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  tooltip: 'رجوع',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null,
          actions: [
            BlocSelector<NotificationsCubit, NotificationsState, bool>(
              selector: (state) =>
                  config.markAllButton && state.unreadCount > 0,
              builder: (context, visible) => visible
                  ? TextButton(
                      key: const Key('notifications.markAllRead'),
                      style: TextButton.styleFrom(
                        foregroundColor: Midnight.action,
                      ),
                      onPressed: () =>
                          context.read<NotificationsCubit>().markAllRead(),
                      child: const Text('قراءة الكل'),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              return switch (state.status) {
                NotificationsStatus.initial || NotificationsStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                _ when state.items.isEmpty => const _EmptyInbox(),
                _ => _InboxList(state: state, config: config),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyInbox extends StatelessWidget {
  const _EmptyInbox();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_none,
            size: 48,
            color: Midnight.muted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا إشعارات بعد',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Midnight.muted),
          ),
        ],
      ),
    );
  }
}

class _InboxList extends StatelessWidget {
  const _InboxList({required this.state, required this.config});

  final NotificationsState state;
  final NotificationConfig config;

  @override
  Widget build(BuildContext context) {
    if (state.status == NotificationsStatus.error && state.message != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(state.message!),
        ),
      );
    }
    if (config.grouping == NotificationGrouping.flat) {
      return ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: state.items.length,
        itemBuilder: (context, index) =>
            NotificationTile(notification: state.items[index]),
      );
    }
    final sections = groupByDay(state.items, DateTime.now());
    return ListView(
      padding: AppFrameInsets.list(context, top: 24, bottom: 24),
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              section.label,
              key: Key('notifications.section.${section.label}'),
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: Midnight.muted),
            ),
          ),
          for (final item in section.items)
            NotificationTile(notification: item),
        ],
      ],
    );
  }
}
