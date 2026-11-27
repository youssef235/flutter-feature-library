import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_support_message.dart';
import '../../domain/repositories/store_support_repository.dart';
import '../../store_support_events.dart';

part 'store_support_state.dart';

/// Coordinates the store support chat (design so3): load the
/// conversation and send messages. Pure UI + events (rule 12): the
/// cubit never knows about orders; quick replies are plain text.
final class StoreSupportCubit extends Cubit<StoreSupportState> {
  StoreSupportCubit({
    required StoreSupportRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreSupportState());

  final StoreSupportRepository _repository;
  final EventBus _eventBus;
  String? _userId;

  String? get userId => _userId;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    _userId = userId;
    emit(state.copyWith(status: StoreSupportStatus.loading));
    try {
      final messages = await _repository.conversation(userId);
      emit(
        StoreSupportState(status: StoreSupportStatus.ready, messages: messages),
      );
    } on StoreSupportException catch (e) {
      emit(
        state.copyWith(
          status: StoreSupportStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// Sends [body] and appends the confirmed message and the agent
  /// reply. Returns false with a failure state when the server refuses.
  Future<bool> send(String body) async {
    final userId = _userId;
    if (userId == null) {
      throw const StoreSupportException(
        'not_loaded',
        'loadFor(userId) must run first',
      );
    }
    if (body.trim().isEmpty) return false;
    emit(state.copyWith(status: StoreSupportStatus.sending));
    try {
      final outcome = await _repository.send(userId, body.trim());
      emit(
        StoreSupportState(
          status: StoreSupportStatus.ready,
          messages: [...state.messages, outcome.message, outcome.reply],
        ),
      );
      _eventBus.emit(
        StoreSupportMessageSent(
          body: outcome.message.body,
          replyBody: outcome.reply.body,
        ),
      );
      return true;
    } on StoreSupportException catch (e) {
      emit(
        state.copyWith(
          status: StoreSupportStatus.failure,
          errorMessage: () => e.message,
        ),
      );
      return false;
    }
  }
}
