import 'package:app_core/app_core.dart';

/// Emitted when the user opens a booking's detail (design b7 -> b8).
final class MyBookingOpened extends AppEvent {
  const MyBookingOpened({required this.bookingId});

  final String bookingId;
}

/// Emitted after a booking was canceled (design b8).
final class MyBookingCanceled extends AppEvent {
  const MyBookingCanceled({required this.bookingId});

  final String bookingId;
}

/// Emitted when the user taps إعادة جدولة (b7/b8). The host routes it
/// to the booking flow; this feature never imports it (rule 11).
final class MyBookingRescheduleRequested extends AppEvent {
  const MyBookingRescheduleRequested({
    required this.bookingId,
    required this.serviceId,
    required this.packageName,
    required this.specialistName,
    required this.venueName,
    required this.durationMin,
    required this.priceEgp,
  });

  final String bookingId;
  final String serviceId;
  final String packageName;
  final String specialistName;
  final String venueName;
  final int durationMin;
  final int priceEgp;
}

/// Emitted when the user taps قيّم on a past booking. The host opens the
/// rating screen; this feature never imports it (rule 11).
final class MyBookingRateRequested extends AppEvent {
  const MyBookingRateRequested({
    required this.bookingId,
    required this.title,
    required this.subtitle,
  });

  final String bookingId;
  final String title;
  final String subtitle;
}

/// Emitted when the user taps احجز تاني on a past or canceled booking.
final class MyBookingRebookRequested extends AppEvent {
  const MyBookingRebookRequested({required this.bookingId});

  final String bookingId;
}

/// One upcoming booking in a [MyBookingsLoaded] payload (plain strings,
/// so listeners never need this feature's types).
final class UpcomingBookingSummary {
  const UpcomingBookingSummary({required this.title, required this.whenLabel});

  final String title;
  final String whenLabel;
}

/// Emitted after the list loaded; carries the upcoming bookings so the
/// host can feed reminders (rule 11).
final class MyBookingsLoaded extends AppEvent {
  const MyBookingsLoaded({required this.upcoming});

  final List<UpcomingBookingSummary> upcoming;
}
