part of 'booking_chat_cubit.dart';

enum BookingChatStatus { loading, ready, failure }

final class BookingChatState {
  const BookingChatState({
    this.status = BookingChatStatus.loading,
    this.thread,
    this.sending = false,
    this.errorMessage,
  });

  final BookingChatStatus status;
  final ChatThread? thread;
  final bool sending;
  final String? errorMessage;

  BookingChatState copyWith({
    BookingChatStatus? status,
    ChatThread? thread,
    bool? sending,
    String? Function()? errorMessage,
  }) =>
      BookingChatState(
        status: status ?? this.status,
        thread: thread ?? this.thread,
        sending: sending ?? this.sending,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
