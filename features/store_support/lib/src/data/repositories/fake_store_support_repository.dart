import '../../domain/entities/store_support_message.dart';
import '../../domain/repositories/store_support_repository.dart';

/// Offline store support conversation seeded with the design's exact
/// chat (so3: ريهام من دعم ستايل هب عن شحنة الطلب SH-2841). Sends append
/// the user message and a canned agent reply; the keyword replies are
/// store-flavored (شحنة/إرجاع/دفع/عنوان) for the offline preview.
final class FakeStoreSupportRepository implements StoreSupportRepository {
  final Map<String, List<StoreSupportMessage>> _threads = {};

  List<StoreSupportMessage> _thread(String userId) =>
      _threads.putIfAbsent(userId, () {
        final now = DateTime.now();
        final base = DateTime(now.year, now.month, now.day, 19, 2);
        return [
          const StoreSupportMessageSeed.agent('أهلاً يا يوسف، معاك ريهام '
                  'من دعم ستايل هب. أقدر أساعدك في إيه النهاردة؟')
              .at(base),
          const StoreSupportMessageSeed.user(
                  'عايز أعرف شحنة طلب SH-2841# وصلت فين')
              .at(base.add(const Duration(minutes: 1))),
          const StoreSupportMessageSeed.agent('لحظة واحدة أشيك ليك... '
                  'شحنتك وصلت مركز توزيع الجيزة ومتوقع تطلع للتوصيل بكرة '
                  'الصبح إن شاء الله.')
              .at(base.add(const Duration(minutes: 2))),
          const StoreSupportMessageSeed.user('تمام جدًا، شكرًا')
              .at(base.add(const Duration(minutes: 2))),
        ];
      });

  @override
  Future<List<StoreSupportMessage>> conversation(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_thread(userId));
  }

  @override
  Future<StoreSupportSendOutcome> send(String userId, String body) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw const StoreSupportException(
          'invalid_input', 'الرسالة فاضية');
    }
    final now = DateTime.now();
    final message = StoreSupportMessage(
        sender: StoreSupportSender.user, body: trimmed, at: now);
    final reply = StoreSupportMessage(
        sender: StoreSupportSender.agent,
        body: cannedReplyFor(trimmed),
        at: now);
    _thread(userId).addAll([message, reply]);
    return StoreSupportSendOutcome(message: message, reply: reply);
  }

  /// Store-flavored canned replies for the offline preview, keyed on the
  /// quick-reply topics (design so3).
  static String cannedReplyFor(String body) {
    if (body.contains('شحنة') || body.contains('تتبع')) {
      return 'بشيك على حالة الشحنة دلوقتي يا فندم، هرد عليك بآخر تحديث '
          'خلال دقيقة.';
    }
    if (body.contains('إرجاع')) {
      return 'تقدر تطلب الإرجاع من صفحة الطلب خلال ١٤ يوم من الاستلام، '
          'وأنا أقدر أساعدك تبدأ الطلب من هنا.';
    }
    if (body.contains('دفع') ||
        body.contains('فلوس') ||
        body.contains('خصم')) {
      return 'حقك علينا. لو الخصم اتم بالغلط هيرجع خلال ٣-٥ أيام عمل، '
          'وجاري مراجعة العملية دلوقتي.';
    }
    if (body.contains('عنوان')) {
      return 'عشان أغير عنوان التوصيل لطلب لسه متسلمش، ابعتلي رقم الطلب '
          'والعنوان الجديد وهعدله فورًا.';
    }
    return 'شكرًا لتواصلك معانا يا فندم. فريق دعم ستايل هب هيرد عليك '
        'خلال دقيقة.';
  }
}

/// Tiny builder so the seeded chat reads like the design transcript.
final class StoreSupportMessageSeed {
  const StoreSupportMessageSeed._(this.sender, this.body);

  const StoreSupportMessageSeed.user(String body)
      : this._(StoreSupportSender.user, body);
  const StoreSupportMessageSeed.agent(String body)
      : this._(StoreSupportSender.agent, body);

  final StoreSupportSender sender;
  final String body;

  StoreSupportMessage at(DateTime at) =>
      StoreSupportMessage(sender: sender, body: body, at: at);
}
