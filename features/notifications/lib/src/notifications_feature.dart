import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'notification_config.dart';
import 'domain/repositories/notifications_repository.dart';
import 'data/repositories/fake_notifications_repository.dart';
import 'presentation/cubit/notifications_cubit.dart';
import 'presentation/screens/notifications_screen.dart';

/// The `notifications` feature module: the signed-in user's inbox, ready
/// to drop into any host app.
///
/// Inject [SpringBootNotificationsRepository] to run against the platform
/// backend; the default [FakeNotificationsRepository] keeps the feature
/// fully usable offline with seeded Arabic sample content.
///
/// Mount-time behavior is set through [NotificationConfig] (rule 9):
/// grouping and the mark-all action, never by editing feature code.
final class NotificationsFeature extends FeatureModule {
  NotificationsFeature({
    NotificationsRepository? repository,
    this.config = const NotificationConfig(),
  }) : _repositoryOverride = repository;

  static const String notificationsRoute = '/notifications';

  /// The mounted configuration; defaults match module.yaml.
  final NotificationConfig config;

  final NotificationsRepository? _repositoryOverride;
  late final NotificationsRepository _repository;
  late final NotificationsCubit _cubit;

  /// The live cubit, available after [init].
  NotificationsCubit get cubit => _cubit;

  /// The repository the feature runs against, available after [init]. A
  /// host that also registers push tokens uses the same client.
  NotificationsRepository get repository => _repository;

  @override
  String get id => 'notifications';

  @override
  String get title => 'Notifications';

  @override
  String get initialRoute => notificationsRoute;

  @override
  void init(FeatureContext context) {
    _repository =
        _repositoryOverride ??
        FakeNotificationsRepository(store: context.storage);
    _cubit = NotificationsCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts: loads the signed-in user's inbox. Safe to
  /// call again after a user switch.
  Future<void> loadFor(String userId) => _cubit.load(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
    notificationsRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: NotificationsScreen(config: config),
    ),
  };
}
