import '../entities/chat.dart';

abstract interface class BookingChatRepository {
  Future<ChatThread> load(String userId);

  /// Sends a message and returns the updated thread.
  Future<ChatThread> send(String userId, String text);
}

final class BookingChatException implements Exception {
  const BookingChatException(this.message);

  final String message;

  @override
  String toString() => 'BookingChatException: $message';
}
