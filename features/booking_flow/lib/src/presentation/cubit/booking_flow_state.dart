part of 'booking_flow_cubit.dart';

enum BookingFlowStatus { loading, ready, failure, confirmed, rescheduled }

/// Immutable view model for the booking flow screens.
final class BookingFlowState {
  const BookingFlowState({
    this.status = BookingFlowStatus.loading,
    this.serviceId = '',
    this.packageName = '',
    this.specialistName = '',
    this.venueName = '',
    this.durationMin = 0,
    this.priceEgp = 0,
    this.availability,
    this.selectedDateId,
    this.selectedTimeLabel,
    this.paymentChoice = 'onsite',
    this.settings = BookingSettings.defaults,
    this.confirming = false,
    this.confirmed,
    this.errorMessage,
    this.rescheduleBookingId,
    this.rescheduling = false,
  });

  final BookingFlowStatus status;

  // The package the flow was started with (from the catalog event).
  final String serviceId;
  final String packageName;
  final String specialistName;
  final String venueName;
  final int durationMin;
  final int priceEgp;

  final BookingAvailability? availability;
  final String? selectedDateId;
  final String? selectedTimeLabel;

  /// "deposit" (العربون), "full" or "onsite" (ادفع في المكان).
  final String paymentChoice;

  /// The owner's payment settings from the server.
  final BookingSettings settings;
  final bool confirming;
  final ConfirmedBooking? confirmed;
  final String? errorMessage;

  /// Set when the flow moves an existing booking instead of creating one.
  final String? rescheduleBookingId;
  final bool rescheduling;

  bool get isReschedule => rescheduleBookingId != null;

  BookingFlowState copyWith({
    BookingFlowStatus? status,
    String? serviceId,
    String? packageName,
    String? specialistName,
    String? venueName,
    int? durationMin,
    int? priceEgp,
    BookingAvailability? availability,
    String? selectedDateId,
    String? Function()? selectedTimeLabel,
    String? paymentChoice,
    BookingSettings? settings,
    bool? confirming,
    ConfirmedBooking? confirmed,
    String? Function()? errorMessage,
    bool? rescheduling,
  }) => BookingFlowState(
    status: status ?? this.status,
    serviceId: serviceId ?? this.serviceId,
    packageName: packageName ?? this.packageName,
    specialistName: specialistName ?? this.specialistName,
    venueName: venueName ?? this.venueName,
    durationMin: durationMin ?? this.durationMin,
    priceEgp: priceEgp ?? this.priceEgp,
    availability: availability ?? this.availability,
    selectedDateId: selectedDateId ?? this.selectedDateId,
    selectedTimeLabel: selectedTimeLabel != null
        ? selectedTimeLabel()
        : this.selectedTimeLabel,
    paymentChoice: paymentChoice ?? this.paymentChoice,
    settings: settings ?? this.settings,
    confirming: confirming ?? this.confirming,
    confirmed: confirmed ?? this.confirmed,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    rescheduleBookingId: rescheduleBookingId,
    rescheduling: rescheduling ?? this.rescheduling,
  );
}
