import '../../domain/entities/support_message.dart';

/// Wire DTO for the backend `SupportConversationResponse` /
/// `SendMessageResponse`: camelCase keys, sender "USER"/"AGENT".
final class SupportMessageDto {
  const SupportMessageDto({required this.message});

  final SupportMessage message;

  factory SupportMessageDto.fromJson(Map<String, dynamic> json) {
    final sender = switch (json['sender'] as String) {
      'USER' => SupportSender.user,
      'AGENT' => SupportSender.agent,
      final other => throw FormatException('Unknown sender: $other'),
    };
    return SupportMessageDto(
      message: SupportMessage(
        sender: sender,
        body: json['body'] as String,
        at: DateTime.parse(json['at'] as String),
      ),
    );
  }
}

/// The conversation response wrapper: `{"messages": [...]}`.
final class SupportConversationDto {
  const SupportConversationDto({required this.messages});

  final List<SupportMessage> messages;

  factory SupportConversationDto.fromJson(Map<String, dynamic> json) {
    return SupportConversationDto(
      messages: (json['messages'] as List<dynamic>? ?? const [])
          .map(
            (e) =>
                SupportMessageDto.fromJson(e as Map<String, dynamic>).message,
          )
          .toList(growable: false),
    );
  }
}

/// The send response wrapper: `{"message": {...}, "reply": {...}}`.
final class SupportSendDto {
  const SupportSendDto({required this.message, required this.reply});

  final SupportMessage message;
  final SupportMessage reply;

  factory SupportSendDto.fromJson(Map<String, dynamic> json) {
    return SupportSendDto(
      message: SupportMessageDto.fromJson(
        json['message'] as Map<String, dynamic>,
      ).message,
      reply: SupportMessageDto.fromJson(
        json['reply'] as Map<String, dynamic>,
      ).message,
    );
  }
}
