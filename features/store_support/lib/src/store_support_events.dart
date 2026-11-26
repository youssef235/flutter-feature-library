import 'package:app_core/app_core.dart';

/// Emitted when the user sends a store-support message and the server
/// confirms. The host may forward it to analytics; the store support
/// feature never imports orders or profile (rule 11).
final class StoreSupportMessageSent extends AppEvent {
  const StoreSupportMessageSent(
      {required this.body, required this.replyBody});

  /// What the user sent.
  final String body;

  /// The canned agent reply the server returned.
  final String replyBody;
}
