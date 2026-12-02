import 'package:feature_booking_chat/feature_booking_chat.dart';

import '../bookings_part.dart';

/// Loads the chat on sign-in.
final class BookingsChatPart extends BookingsPart {
  const BookingsChatPart();

  @override
  void loadFor(BookingsWiring w, String uid) {
    w.feature<BookingChatFeature>()?.loadFor(uid);
  }
}
