import 'package:app_core/app_core.dart';

import '../../domain/entities/chat.dart';

/// A time as the app draws it: the app's own digits (٩:٠٩ م in Arabic, 9:09 PM
/// in English). The backend formats some labels with Latin digits, so a reply
/// sent from the dashboard landed in the bubble in different digits from the
/// message beside it. The labels are normalized here, where the wire turns into
/// the entity, and they follow the app's language rather than forcing Arabic.
String arabicTimeDigits(String label) => AppMoney.digits(label);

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
