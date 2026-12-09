import '../../domain/entities/chat.dart';

/// A time as the app draws it: Arabic-Indic digits (٩:٠٩ م). The backend
/// formats some labels with Latin digits (9:09 م), so a reply sent from the
/// dashboard landed in the bubble in different digits from the message beside
/// it. The labels are normalized here, where the wire turns into the entity.
String arabicTimeDigits(String label) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return label.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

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
            timeLabel: arabicTimeDigits(m['timeLabel'] as String),
          );
        })
        .toList(growable: false),
  );
}
