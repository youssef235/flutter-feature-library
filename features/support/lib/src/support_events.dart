import 'package:app_core/app_core.dart';

/// Emitted when the user sends a support message and the server confirms.
/// The host may forward it to analytics; the support feature never
/// imports orders or profile.
final class SupportMessageSent extends AppEvent {
  const SupportMessageSent({required this.body, required this.replyBody});

  /// What the user sent.
  final String body;

  /// The canned agent reply the server returned.
  final String replyBody;
}
