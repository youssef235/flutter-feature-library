import 'package:feature_booking_flow/feature_booking_flow.dart';

import '../bookings_part.dart';

/// Tells the flow who signed in, and closes the wizard back to the bookings
/// screens when it finishes.
final class BookingsFlowPart extends BookingsPart {
  const BookingsFlowPart();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingFlowFinished>().listen((_) {
      w.navigator()?.popUntil(
        (route) =>
            route.isFirst ||
            (route.settings.name?.startsWith('/preview/') ?? false) ||
            route.settings.name == '/booking-home' ||
            route.settings.name == '/my-bookings',
      );
    });
  }

  @override
  void loadFor(BookingsWiring w, String uid) {
    w.feature<BookingFlowFeature>()?.onUserSignedIn(uid);
  }
}
