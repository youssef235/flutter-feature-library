import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../notification_config.dart';
import '../../notifications_strings.dart';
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
    this.strings,
  });

  final NotificationConfig config;

  /// Null reads the app's own language at build time.
  final NotificationsStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? NotificationsStrings.forAppLanguage;
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.title),
          centerTitle: true,
          // Flutter's own back button names itself «Back» in English, in an
          // app that speaks Arabic.
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  tooltip: s.back,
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
                      child: Text(s.markAllRead),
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
                _ when state.items.isEmpty => _EmptyInbox(s: s),
                _ => _InboxList(state: state, config: config, strings: strings),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyInbox extends StatelessWidget {
  const _EmptyInbox({this.s});

  /// Null reads the app's own language.
  final NotificationsStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? NotificationsStrings.forAppLanguage;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none, size: 48, color: Midnight.muted),
          const SizedBox(height: AppSpacing.sm),
          Text(
            t.empty,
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
  const _InboxList({required this.state, required this.config, this.strings});

  /// Null reads the app's own language.
  final NotificationsStrings? strings;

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
        itemBuilder: (context, index) => NotificationTile(
          notification: state.items[index],
          strings: strings,
        ),
      );
    }
    final sections = groupByDay(state.items, DateTime.now(), strings);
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
