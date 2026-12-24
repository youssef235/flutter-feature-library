import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_notification.dart';
import '../../notifications_strings.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../../notifications_events.dart';
import 'notifications_state.dart';

/// Owns the notifications feature's state: the loaded inbox and every
/// side effect (loading, marking read, event emission). Widgets stay pure.
final class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required NotificationsRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const NotificationsState());

  final NotificationsRepository _repository;
  final EventBus _eventBus;

  /// The user whose inbox is loaded; remembered so screen actions (mark
  /// all read) need no id passed through the UI layer.
  String? _userId;

  /// Loads the signed-in user's inbox. Safe to call again after a user
  /// switch or when the screen regains focus.
  Future<void> load(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: NotificationsStatus.loading));
    try {
      final items = await _repository.fetchNotifications(userId);
      _emitReady(items);
    } on Exception catch (error) {
      emit(
        NotificationsState(
          status: NotificationsStatus.error,
          message: _describe(error),
        ),
      );
    }
  }

  /// Marks the whole inbox read. Emits [UnreadNotificationsChanged] so
  /// host badges clear. No-op before any [load].
  Future<void> markAllRead() async {
    final userId = _userId;
    if (userId == null || state.unreadCount == 0) return;
    try {
      final items = await _repository.markAllRead(userId);
      _emitReady(items);
    } on NotificationsException catch (error) {
      emit(
        state.copyWith(
          status: NotificationsStatus.error,
          message: error.message,
        ),
      );
    }
  }

  /// Creates an inbox entry for the loaded user (owner side) and shows it
  /// at the top of the list. Returns the stored entry, or null on failure.
  Future<AppNotification?> send({
    required String title,
    required String body,
  }) async {
    final userId = _userId;
    if (userId == null) return null;
    try {
      final entry = await _repository.send(userId, title: title, body: body);
      _emitReady([entry, ...state.items]);
      return entry;
    } on NotificationsException catch (error) {
      emit(
        state.copyWith(
          status: NotificationsStatus.error,
          message: error.message,
        ),
      );
      return null;
    }
  }

  void _emitReady(List<AppNotification> items) {
    emit(NotificationsState(status: NotificationsStatus.ready, items: items));
    _eventBus.emit(
      UnreadNotificationsChanged(items.where((item) => !item.isRead).length),
    );
  }

  String _describe(Exception error) => error is NotificationsException
      ? error.message
      : NotificationsStrings.forAppLanguage.unavailable;
}
