import 'package:app_core/app_core.dart';

/// Emitted when a booking flow starts (the host heard
/// BookingSlotSelectionRequested from the catalog — over the bus,
/// never by import, rule 11).
final class BookingFlowStarted extends AppEvent {
  const BookingFlowStarted({required this.serviceId});

  final String serviceId;
}

/// Emitted when the user confirms a slot (تأكيد الموعد, b5 -> b6).
final class BookingSlotConfirmed extends AppEvent {
  const BookingSlotConfirmed({
    required this.serviceId,
    required this.dateId,
    required this.timeLabel,
  });

  final String serviceId;
  final String dateId;
  final String timeLabel;
}

/// Emitted when the backend confirms the booking (design b6). The
/// حجوزاتي list picks it up on the bus, never by import.
final class BookingConfirmed extends AppEvent {
  const BookingConfirmed({
    required this.bookingId,
    required this.payNowEgp,
    required this.paymentChoice,
    this.remainingEgp = 0,
    this.userId = '',
    this.serviceName = '',
    this.specialistName = '',
    this.venueName = '',
    this.dateLabel = '',
    this.timeLabel = '',
  });

  final String bookingId;

  /// Who the booking was confirmed for. The deposit is opened for this same
  /// customer, so a preview that runs as its sample customer still pays as
  /// that customer instead of finding no user at all.
  final String userId;

  /// What the booking is for, so the deposit screen can show the summary
  /// without asking the server again.
  final String serviceName;
  final String specialistName;
  final String venueName;
  final String dateLabel;
  final String timeLabel;
  final int payNowEgp;
  final String paymentChoice;

  /// What the customer pays on arrival, from the same confirmation. The
  /// deposit screen shows it; it never derives it from the price.
  final int remainingEgp;
}

/// Emitted when the user taps تمام on the confirmation screen. The host
/// closes the whole booking flow (rule 11: the flow never navigates the
/// host's stack by route name).
final class BookingFlowFinished extends AppEvent {
  const BookingFlowFinished();
}

/// Emitted when an existing booking was moved to a new slot. The host
/// refreshes حجوزاتي over the bus (rule 11).
final class BookingRescheduled extends AppEvent {
  const BookingRescheduled({
    required this.bookingId,
    required this.dateId,
    required this.timeLabel,
  });

  final String bookingId;
  final String dateId;
  final String timeLabel;
}
