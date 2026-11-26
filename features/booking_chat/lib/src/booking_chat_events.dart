import 'package:app_core/app_core.dart';

/// Emitted after the user's message was sent to the venue.
final class BookingChatMessageSent extends AppEvent {
  const BookingChatMessageSent({required this.text});

  final String text;
}
