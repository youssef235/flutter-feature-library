import '../../domain/entities/chat.dart';
import '../../domain/repositories/booking_chat_repository.dart';

/// Offline thread seeded with the design bo2 conversation.
final class FakeBookingChatRepository implements BookingChatRepository {
  final List<ChatMessage> _messages = [
    const ChatMessage(
      id: 'm-1',
      fromUser: true,
      text: 'عندكم مكان لركن العربية؟',
      timeLabel: '٠٦:٤٠ م',
    ),
    const ChatMessage(
      id: 'm-2',
      fromUser: false,
      text:
          'أهلاً! آه عندنا جراج خاص في الشارع اللي ورا الصالون، مجاني لعملائنا.',
      timeLabel: '٠٦:٤٠ م',
    ),
  ];

  ChatThread _thread() => ChatThread(
    venueName: 'صالون إليجانس — الدقي',
    status: 'متاحين — بيردوا في دقايق',
    quickReplies: const ['الأسعار', 'مواعيد الشغل', 'حجز مجموعة', 'كلموني'],
    messages: List.of(_messages),
  );

  @override
  Future<ChatThread> load(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _thread();
  }

  @override
  Future<ChatThread> send(String userId, String text) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final t = text.trim();
    if (t.isEmpty) throw const BookingChatException('اكتب رسالة الأول');
    final n = _messages.length;
    _messages
      ..add(
        ChatMessage(
          id: 'm-${n + 1}',
          fromUser: true,
          text: t,
          timeLabel: '٠٦:٤٤ م',
        ),
      )
      ..add(
        ChatMessage(
          id: 'm-${n + 2}',
          fromUser: false,
          text: 'استلمنا استفسارك وهنرد عليك في دقايق.',
          timeLabel: '٠٦:٤٤ م',
        ),
      );
    return _thread();
  }
}
