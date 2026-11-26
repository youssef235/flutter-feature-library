import '../entities/support_message.dart';

/// What one send produced: the stored user bubble plus the agent reply.
final class SupportSendOutcome {
  const SupportSendOutcome({required this.message, required this.reply});

  final SupportMessage message;
  final SupportMessage reply;
}

/// Per-user support conversation persistence.
abstract interface class SupportRepository {
  /// Oldest first, so the chat renders top to bottom.
  Future<List<SupportMessage>> conversation(String userId);

  /// Sends the user's message; the server stores it and answers with a
  /// canned agent reply. Throws [SupportException] on failure.
  Future<SupportSendOutcome> send(String userId, String body);
}

/// Domain failure for the support feature; [message] is user-presentable.
final class SupportException implements Exception {
  const SupportException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'SupportException($code): $message';
}
