import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/support_message.dart';
import '../../domain/repositories/support_repository.dart';
import '../../support_events.dart';

part 'support_state.dart';

/// Coordinates the support chat (design ro4): load the conversation and
/// send messages. Pure UI + events (rule 12): the cubit never knows about
/// orders; quick replies are plain text.
final class SupportCubit extends Cubit<SupportState> {
  SupportCubit({
    required SupportRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const SupportState());

  final SupportRepository _repository;
  final EventBus _eventBus;
  String? _userId;

  String? get userId => _userId;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    _userId = userId;
    emit(state.copyWith(status: SupportStatus.loading));
    try {
      final messages = await _repository.conversation(userId);
      emit(SupportState(status: SupportStatus.ready, messages: messages));
    } on SupportException catch (e) {
      emit(
        state.copyWith(
          status: SupportStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// Sends [body] and appends the confirmed message and the agent reply.
  /// Returns false with a failure state when the server refuses.
  Future<bool> send(String body) async {
    final userId = _userId;
    if (userId == null) {
      throw const SupportException(
        'not_loaded',
        'loadFor(userId) must run first',
      );
    }
    if (body.trim().isEmpty) return false;
    emit(state.copyWith(status: SupportStatus.sending));
    try {
      final outcome = await _repository.send(userId, body.trim());
      emit(
        SupportState(
          status: SupportStatus.ready,
          messages: [...state.messages, outcome.message, outcome.reply],
        ),
      );
      _eventBus.emit(
        SupportMessageSent(
          body: outcome.message.body,
          replyBody: outcome.reply.body,
        ),
      );
      return true;
    } on SupportException catch (e) {
      emit(
        state.copyWith(
          status: SupportStatus.failure,
          errorMessage: () => e.message,
        ),
      );
      return false;
    }
  }
}
