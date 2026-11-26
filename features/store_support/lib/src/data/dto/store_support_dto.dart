import '../../domain/entities/store_support_message.dart';

/// Wire DTO for the backend `SupportConversationResponse` /
/// `SendMessageResponse`: camelCase keys, sender "USER"/"AGENT". Shared
/// with every template's support chat, so the store variant parses the
/// same shape.
final class StoreSupportMessageDto {
  const StoreSupportMessageDto({required this.message});

  final StoreSupportMessage message;

  factory StoreSupportMessageDto.fromJson(Map<String, dynamic> json) {
    final sender = switch (json['sender'] as String) {
      'USER' => StoreSupportSender.user,
      'AGENT' => StoreSupportSender.agent,
      final other => throw FormatException('Unknown sender: $other'),
    };
    return StoreSupportMessageDto(
      message: StoreSupportMessage(
        sender: sender,
        body: json['body'] as String,
        at: DateTime.parse(json['at'] as String),
      ),
    );
  }
}

/// The conversation response wrapper: `{"messages": [...]}`.
final class StoreSupportConversationDto {
  const StoreSupportConversationDto({required this.messages});

  final List<StoreSupportMessage> messages;

  factory StoreSupportConversationDto.fromJson(
      Map<String, dynamic> json) {
    return StoreSupportConversationDto(
      messages: (json['messages'] as List<dynamic>? ?? const [])
          .map((e) => StoreSupportMessageDto.fromJson(
                  e as Map<String, dynamic>)
              .message)
          .toList(growable: false),
    );
  }
}

/// The send response wrapper: `{"message": {...}, "reply": {...}}`.
final class StoreSupportSendDto {
  const StoreSupportSendDto({required this.message, required this.reply});

  final StoreSupportMessage message;
  final StoreSupportMessage reply;

  factory StoreSupportSendDto.fromJson(Map<String, dynamic> json) {
    return StoreSupportSendDto(
      message: StoreSupportMessageDto.fromJson(
              json['message'] as Map<String, dynamic>)
          .message,
      reply: StoreSupportMessageDto.fromJson(
              json['reply'] as Map<String, dynamic>)
          .message,
    );
  }
}
