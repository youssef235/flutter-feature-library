/// Who sent a store support chat bubble (design so3: in = ريهام, out =
/// the shopper).
enum StoreSupportSender { user, agent }

/// One store support chat bubble: sender, body, timestamp.
final class StoreSupportMessage {
  const StoreSupportMessage({
    required this.sender,
    required this.body,
    required this.at,
  });

  final StoreSupportSender sender;
  final String body;
  final DateTime at;

  bool get isFromUser => sender == StoreSupportSender.user;

  @override
  bool operator ==(Object other) =>
      other is StoreSupportMessage &&
      other.sender == sender &&
      other.body == body &&
      other.at == at;

  @override
  int get hashCode => Object.hash(sender, body, at);
}
