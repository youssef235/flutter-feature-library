final class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.fromUser,
    required this.text,
    required this.timeLabel,
  });

  final String id;
  final bool fromUser;
  final String text;
  final String timeLabel;
}

final class ChatThread {
  const ChatThread({
    required this.venueName,
    required this.status,
    required this.quickReplies,
    required this.messages,
  });

  final String venueName;
  final String status;
  final List<String> quickReplies;
  final List<ChatMessage> messages;
}
