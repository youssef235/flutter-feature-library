import '../../domain/entities/support_message.dart';
import '../../domain/repositories/support_repository.dart';

/// Offline support conversation seeded with the design's exact chat
/// (ro4: سارة من الدعم عن الطلب #١٠٤٣). Sends append the user message and
/// a canned agent reply mirroring the backend's keyword replies.
final class FakeSupportRepository implements SupportRepository {
  final Map<String, List<SupportMessage>> _threads = {};

  List<SupportMessage> _thread(String userId) =>
      _threads.putIfAbsent(userId, () {
        final now = DateTime.now();
        final base = DateTime(now.year, now.month, now.day, 22, 15);
        return [
          const SupportMessageSeed.agent(
            'أهلًا يا فندم، معاك سارة من الدعم. أقدر أساعدك في إيه؟',
          ).at(base),
          const SupportMessageSeed.user(
            'أهلين، الطلب #١٠٤٣ اتأخر عن الوقت المكتوب',
          ).at(base.add(const Duration(minutes: 1))),
          const SupportMessageSeed.agent(
            'حقك علينا والله. الطيار عنده زحمة '
            'في التحرير، هيوصل خلال ٨ دقايق كحد أقصى. وضفنا ٥٠ نقطة '
            'ولاء لحسابك تعويض',
          ).at(base.add(const Duration(minutes: 2))),
          const SupportMessageSeed.user(
            'تمام، شكرًا ليكي',
          ).at(base.add(const Duration(minutes: 3))),
        ];
      });

  @override
  Future<List<SupportMessage>> conversation(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_thread(userId));
  }

  @override
  Future<SupportSendOutcome> send(String userId, String body) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw const SupportException('invalid_input', 'الرسالة فاضية');
    }
    final now = DateTime.now();
    final message = SupportMessage(
      sender: SupportSender.user,
      body: trimmed,
      at: now,
    );
    final reply = SupportMessage(
      sender: SupportSender.agent,
      body: cannedReplyFor(trimmed),
      at: now,
    );
    _thread(userId).addAll([message, reply]);
    return SupportSendOutcome(message: message, reply: reply);
  }

  /// Mirrors the backend's SupportAutoReply keyword matching.
  static String cannedReplyFor(String body) {
    if (body.contains('طلب')) {
      return 'وصلنا استفسارك عن الطلب يا فندم، جاري مراجعته مع المطعم '
          'وهنرد عليك خلال دقيقة.';
    }
    if (body.contains('دفع') || body.contains('فلوس') || body.contains('خصم')) {
      return 'حقك علينا. لو الخصم اتم بالغلط هيرجع خلال من ٣ لـ ٥ أيام عمل، '
          'وجاري مراجعة العملية دلوقتي.';
    }
    return 'شكرًا لتواصلك معانا يا فندم. فريق الدعم هيرد عليك خلال دقيقة.';
  }
}

/// Tiny builder so the seeded chat reads like the design transcript.
final class SupportMessageSeed {
  const SupportMessageSeed._(this.sender, this.body);

  const SupportMessageSeed.user(String body) : this._(SupportSender.user, body);
  const SupportMessageSeed.agent(String body)
    : this._(SupportSender.agent, body);

  final SupportSender sender;
  final String body;

  SupportMessage at(DateTime at) =>
      SupportMessage(sender: sender, body: body, at: at);
}
