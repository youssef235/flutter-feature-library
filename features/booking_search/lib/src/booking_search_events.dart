import 'package:app_core/app_core.dart';

/// Emitted when the user taps a result card; the host opens the venue.
final class BookingSearchVenueSelected extends AppEvent {
  const BookingSearchVenueSelected({
    required this.venueId,
    required this.venueName,
  });

  final String venueId;
  final String venueName;
}
