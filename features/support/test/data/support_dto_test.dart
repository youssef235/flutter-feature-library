import 'package:feature_support/feature_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('conversation DTO parses the backend wire shape', () {
    final dto = SupportConversationDto.fromJson({
      'messages': [
        {'sender': 'USER', 'body': 'أهلين', 'at': '2026-11-26T22:16:00Z'},
        {
          'sender': 'AGENT',
          'body': 'أهلًا يا فندم',
          'at': '2026-11-26T22:15:00Z',
        },
      ],
    });
    expect(dto.messages, hasLength(2));
    expect(dto.messages[0].sender, SupportSender.user);
    expect(dto.messages[0].body, 'أهلين');
    expect(dto.messages[1].sender, SupportSender.agent);
  });

  test('send DTO parses message + reply', () {
    final dto = SupportSendDto.fromJson({
      'message': {
        'sender': 'USER',
        'body': 'الطلب اتأخر',
        'at': '2026-11-26T22:20:00Z',
      },
      'reply': {
        'sender': 'AGENT',
        'body': 'جاري المراجعة',
        'at': '2026-11-26T22:20:00Z',
      },
    });
    expect(dto.message.isFromUser, isTrue);
    expect(dto.reply.sender, SupportSender.agent);
  });

  test('an unknown sender is rejected', () {
    expect(
      () => SupportMessageDto.fromJson({
        'sender': 'BOT',
        'body': 'x',
        'at': '2026-11-26T22:20:00Z',
      }),
      throwsFormatException,
    );
  });

  test('an empty conversation parses to an empty list', () {
    expect(SupportConversationDto.fromJson(const {}).messages, isEmpty);
  });
}
