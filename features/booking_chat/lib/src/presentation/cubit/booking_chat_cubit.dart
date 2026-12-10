import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_chat_events.dart';
import '../../domain/entities/chat.dart';
import '../../domain/repositories/booking_chat_repository.dart';

part 'booking_chat_state.dart';

/// Coordinates the inquiry chat (design bo2). Pure UI + events.
final class BookingChatCubit extends Cubit<BookingChatState> {
  BookingChatCubit({
    required BookingChatRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const BookingChatState());

  final BookingChatRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: BookingChatStatus.loading));
    try {
      final t = await _repository.load(userId);
      emit(
        state.copyWith(
          status: BookingChatStatus.ready,
          thread: t,
          errorMessage: () => null,
        ),
      );
    } on BookingChatException catch (e) {
      emit(
        state.copyWith(
          status: BookingChatStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// Re-reads the thread without clearing what is on screen: the venue's
  /// answer arrives while the app is open, and a customer who opens the chat
  /// again should see it. A failure keeps the messages already shown.
  Future<void> refresh(String userId) async {
    if (state.thread == null) return loadFor(userId);
    try {
      final t = await _repository.load(userId);
      emit(state.copyWith(thread: t, errorMessage: () => null));
    } on BookingChatException {
      // The thread on screen is still the truth we had; leave it.
    }
  }

  /// Sends free text or a quick reply chip.
  Future<void> send(String userId, String text) async {
    if (state.sending || text.trim().isEmpty) return;
    emit(state.copyWith(sending: true, errorMessage: () => null));
    try {
      final t = await _repository.send(userId, text);
      emit(state.copyWith(thread: t, sending: false));
      _eventBus.emit(BookingChatMessageSent(text: text.trim()));
    } on BookingChatException catch (e) {
      emit(state.copyWith(sending: false, errorMessage: () => e.message));
    }
  }
}
