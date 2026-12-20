part of 'booking_payment_cubit.dart';

/// Where the deposit stands on the screen.
enum BookingPaymentStatus {
  /// Ready to start a payment.
  ready,

  /// The booking needs no deposit (a zero deposit is a valid server answer).
  nothingToPay,

  /// The intent is being created.
  creating,

  /// Waiting for the gateway's outcome, read back from the server.
  waiting,
  paid,
  failed,
  timedOut,

  /// The server's intent and the booking disagree on the amount.
  amountMismatch,

  /// The intent could not be created at all.
  failure,
}

/// Immutable view model for the deposit screen.
final class BookingPaymentState {
  const BookingPaymentState({
    this.bookingNumber = '',
    this.payNowEgp = 0,
    this.remainingEgp = 0,
    this.serviceName = '',
    this.specialistName = '',
    this.venueName = '',
    this.dateLabel = '',
    this.timeLabel = '',
    this.status = BookingPaymentStatus.ready,
    this.intent,
    this.errorMessage,
  });

  final String bookingNumber;

  /// The deposit the server put on the confirmation.
  final int payNowEgp;

  /// What is left to pay on arrival, from the same confirmation.
  final int remainingEgp;

  /// The booking the deposit belongs to, as the confirmation described it.
  final String serviceName;
  final String specialistName;
  final String venueName;
  final String dateLabel;
  final String timeLabel;

  final BookingPaymentStatus status;
  final DepositIntent? intent;
  final String? errorMessage;

  bool get paying =>
      status == BookingPaymentStatus.creating ||
      status == BookingPaymentStatus.waiting;

  bool get paid => status == BookingPaymentStatus.paid;

  /// The amount the screen shows as charged: the server's intent figure when
  /// one exists, else the booking's own deposit.
  int get amountMinor => intent?.amountMinor ?? payNowEgp * 100;

  BookingPaymentState copyWith({
    String? bookingNumber,
    int? payNowEgp,
    int? remainingEgp,
    String? serviceName,
    String? specialistName,
    String? venueName,
    String? dateLabel,
    String? timeLabel,
    BookingPaymentStatus? status,
    DepositIntent? Function()? intent,
    String? Function()? errorMessage,
  }) => BookingPaymentState(
    bookingNumber: bookingNumber ?? this.bookingNumber,
    payNowEgp: payNowEgp ?? this.payNowEgp,
    remainingEgp: remainingEgp ?? this.remainingEgp,
    serviceName: serviceName ?? this.serviceName,
    specialistName: specialistName ?? this.specialistName,
    venueName: venueName ?? this.venueName,
    dateLabel: dateLabel ?? this.dateLabel,
    timeLabel: timeLabel ?? this.timeLabel,
    status: status ?? this.status,
    intent: intent == null ? this.intent : intent(),
    errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
  );
}
