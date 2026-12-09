import '../../domain/entities/chat.dart';

/// camelCase mirror of the backend chat thread response.
final class ChatDto {
  const ChatDto._();

  static ChatThread fromJson(Map<String, dynamic> json) => ChatThread(
    // Optional on the wire: a thread the backend opens without a venue name,
    // a status or a set of quick replies still has to render, not throw.
    venueName: json['venueName'] as String? ?? '',
    status: json['status'] as String? ?? '',
    quickReplies: (json['quickReplies'] as List<dynamic>? ?? const [])
        .cast<String>(),
    messages: (json['messages'] as List<dynamic>? ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return ChatMessage(
            id: m['id'] as String,
            fromUser: m['from'] == 'user',
            text: m['text'] as String,
            timeLabel: m['timeLabel'] as String,
          );
        })
        .toList(growable: false),
  );
}
