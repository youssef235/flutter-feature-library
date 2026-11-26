part of 'booking_reminders_cubit.dart';

enum BookingRemindersStatus { loading, ready, failure }

final class BookingRemindersState {
  const BookingRemindersState({
    this.status = BookingRemindersStatus.loading,
    this.view,
    this.upcoming = const [],
    this.errorMessage,
  });

  final BookingRemindersStatus status;
  final RemindersView? view;
  final List<UpcomingReminder> upcoming;
  final String? errorMessage;

  BookingRemindersState copyWith({
    BookingRemindersStatus? status,
    RemindersView? view,
    List<UpcomingReminder>? upcoming,
    String? Function()? errorMessage,
  }) =>
      BookingRemindersState(
        status: status ?? this.status,
        view: view ?? this.view,
        upcoming: upcoming ?? this.upcoming,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
