import 'package:feature_store_support/feature_store_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the conversation payload parses sender and timestamps', () {
    final dto = StoreSupportConversationDto.fromJson(const {
      'messages': [
        {'sender': 'AGENT', 'body': 'أهلاً', 'at': '2026-11-26T19:02:00Z'},
        {'sender': 'USER', 'body': 'وين الشحنة؟', 'at': '2026-11-26T19:03:00Z'},
      ],
    });
    expect(dto.messages, hasLength(2));
    expect(dto.messages.first.sender, StoreSupportSender.agent);
    expect(dto.messages.first.isFromUser, isFalse);
    expect(dto.messages.last.sender, StoreSupportSender.user);
    expect(dto.messages.last.body, 'وين الشحنة؟');
  });

  test('the send payload carries the message and its reply', () {
    final dto = StoreSupportSendDto.fromJson(const {
      'message': {
        'sender': 'USER',
        'body': 'تتبع طلبي',
        'at': '2026-11-26T19:10:00Z',
      },
      'reply': {
        'sender': 'AGENT',
        'body': 'بشيك دلوقتي',
        'at': '2026-11-26T19:10:01Z',
      },
    });
    expect(dto.message.body, 'تتبع طلبي');
    expect(dto.reply.sender, StoreSupportSender.agent);
  });

  test('an unknown sender fails loudly', () {
    expect(
      () => StoreSupportMessageDto.fromJson(const {
        'sender': 'BOT',
        'body': 'x',
        'at': '2026-11-26T19:00:00Z',
      }),
      throwsFormatException,
    );
  });
}
