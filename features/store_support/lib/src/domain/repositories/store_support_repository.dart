import '../entities/store_support_message.dart';

/// What one send produced: the stored user bubble plus the agent reply.
final class StoreSupportSendOutcome {
  const StoreSupportSendOutcome(
      {required this.message, required this.reply});

  final StoreSupportMessage message;
  final StoreSupportMessage reply;
}

/// Per-user store support conversation persistence. Over the wire this
/// reuses the platform's generic support backend
/// (`/api/v1/support/{userId}/messages`).
abstract interface class StoreSupportRepository {
  /// Oldest first, so the chat renders top to bottom.
  Future<List<StoreSupportMessage>> conversation(String userId);

  /// Sends the user's message; the server stores it and answers with a
  /// canned agent reply. Throws [StoreSupportException] on failure.
  Future<StoreSupportSendOutcome> send(String userId, String body);
}

/// Domain failure for the store support feature; [message] is
/// user-presentable.
final class StoreSupportException implements Exception {
  const StoreSupportException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreSupportException($code): $message';
}
