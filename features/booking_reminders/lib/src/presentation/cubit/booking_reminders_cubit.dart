import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_reminders_events.dart';
import '../../domain/entities/reminders.dart';
import '../../domain/repositories/booking_reminders_repository.dart';

part 'booking_reminders_state.dart';

/// Coordinates the reminder settings (design b9). Pure UI + events.
final class BookingRemindersCubit extends Cubit<BookingRemindersState> {
  BookingRemindersCubit({
    required BookingRemindersRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const BookingRemindersState());

  final BookingRemindersRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: BookingRemindersStatus.loading));
    try {
      final view = await _repository.load(userId);
      emit(
        state.copyWith(
          status: BookingRemindersStatus.ready,
          view: view,
          errorMessage: () => null,
        ),
      );
    } on BookingRemindersException catch (e) {
      emit(
        state.copyWith(
          status: BookingRemindersStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// The host feeds the upcoming bookings (it hears them on the bus).
  void setUpcoming(List<UpcomingReminder> upcoming) =>
      emit(state.copyWith(upcoming: upcoming));

  /// Flips one switch and saves all three.
  Future<void> toggle(String userId, String key, bool value) async {
    final view = state.view;
    if (view == null) return;
    bool pick(String k) => k == key ? value : view.isEnabled(k);
    try {
      final saved = await _repository.update(
        userId,
        dayBefore: pick('dayBefore'),
        twoHours: pick('twoHours'),
        travelAlert: pick('travelAlert'),
      );
      emit(state.copyWith(view: saved, errorMessage: () => null));
      _eventBus.emit(BookingRemindersChanged(enabledCount: saved.enabledCount));
    } on BookingRemindersException catch (e) {
      emit(state.copyWith(errorMessage: () => e.message));
    }
  }
}
