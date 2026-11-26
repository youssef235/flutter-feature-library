/// Who sent a support chat bubble (design ro4: in = agent, out = user).
enum SupportSender { user, agent }

/// One support chat bubble: sender, body, timestamp.
final class SupportMessage {
  const SupportMessage({
    required this.sender,
    required this.body,
    required this.at,
  });

  final SupportSender sender;
  final String body;
  final DateTime at;

  bool get isFromUser => sender == SupportSender.user;

  @override
  bool operator ==(Object other) =>
      other is SupportMessage &&
      other.sender == sender &&
      other.body == body &&
      other.at == at;

  @override
  int get hashCode => Object.hash(sender, body, at);
}
