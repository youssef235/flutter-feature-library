/// A booking the backend confirmed (design b6 -> b7). The deposit
/// payment is a recorded choice only — no real charge happens (stub).
final class ConfirmedBooking {
  const ConfirmedBooking({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.specialistName,
    required this.venueName,
    required this.dateId,
    required this.dateLabel,
    required this.timeLabel,
    required this.period,
    this.periodLabel = '',
    required this.durationMin,
    required this.priceEgp,
    required this.paymentChoice,
    required this.payNowEgp,
    required this.remainingEgp,
    required this.status,
  });

  final String id;
  final String serviceId;
  final String serviceName;
  final String specialistName;
  final String venueName;
  final String dateId;
  final String dateLabel;
  final String timeLabel;
  final String period;

  /// The server's own word for the half of the day when it sends one.
  final String periodLabel;
  final int durationMin;
  final int priceEgp;

  /// "deposit" or "full".
  final String paymentChoice;
  final int payNowEgp;
  final int remainingEgp;
  final String status;

  @override
  bool operator ==(Object other) =>
      other is ConfirmedBooking &&
      other.id == id &&
      other.payNowEgp == payNowEgp &&
      other.status == status;

  @override
  int get hashCode => Object.hash(id, payNowEgp, status);
}
