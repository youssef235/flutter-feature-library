import 'package:app_core/app_core.dart';

/// Emitted when the user opens a service detail from the home (design
/// b1 -> b2).
final class BookingServiceOpened extends AppEvent {
  const BookingServiceOpened({required this.serviceId});

  final String serviceId;
}

/// Emitted when the user opens a specialist profile (design b1/b3).
final class BookingSpecialistOpened extends AppEvent {
  const BookingSpecialistOpened({required this.specialistId});

  final String specialistId;
}

/// Emitted when the user taps a nearby venue card (design b1 قريب
/// منك). The host decides what venue browsing means; the catalog
/// feature never imports another feature (rule 11).
final class BookingVenueOpened extends AppEvent {
  const BookingVenueOpened({required this.venueId});

  final String venueId;
}

/// Emitted when the user taps اختار الموعد on the service detail
/// (design b2): the booking flow picks this up on the bus, never by
/// import.
final class BookingSlotSelectionRequested extends AppEvent {
  const BookingSlotSelectionRequested({
    required this.serviceId,
    required this.packageName,
    required this.priceEgp,
    required this.venueName,
    required this.durationMin,
    this.specialistName,
  });

  final String serviceId;
  final String packageName;
  final int priceEgp;
  final String venueName;
  final int durationMin;

  /// Null when the service data carries no specialist.
  final String? specialistName;
}

/// Emitted when the user taps احجز مع <name> on the specialist profile
/// (design b3).
final class BookingWithSpecialistRequested extends AppEvent {
  const BookingWithSpecialistRequested({required this.specialistId});

  final String specialistId;
}

/// Where a bookings-home control wants to go. The host maps it onto the
/// right feature route (rule 11: the catalog never imports other features).
enum BookingNavDestination { myBookings, profile, search }

/// Emitted when the user taps the bottom tabs, the avatar, the search bar
/// or a specialty tile on the bookings home. A specialty tile carries its
/// name in [query] so the host can pre-fill the search.
final class BookingNavRequested extends AppEvent {
  const BookingNavRequested({required this.destination, this.query});

  final BookingNavDestination destination;

  /// The specialty name when the tap came from a specialty tile.
  final String? query;
}
