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
  const MyBookingRescheduleRequested({required this.bookingId});

  final String bookingId;
}

/// Emitted when the user taps احجز تاني on a past or canceled booking.
final class MyBookingRebookRequested extends AppEvent {
  const MyBookingRebookRequested({required this.bookingId});

  final String bookingId;
}
