import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_flow_strings.dart';
import '../../domain/booking_start_time.dart';
import '../../domain/customer_phone.dart';
import '../../domain/entities/booking_availability.dart';
import '../../domain/entities/booking_settings.dart';
import '../../domain/entities/confirmed_booking.dart';
import '../../domain/repositories/booking_flow_repository.dart';
import '../../booking_flow_events.dart';

part 'booking_flow_state.dart';

/// Coordinates the booking flow (designs b4-b6): load availability,
/// pick a day, pick a slot, choose the payment, confirm. Pure UI +
/// events (rule 12): the confirmed booking leaves as BookingConfirmed;
/// the cubit never knows about حجوزاتي.
final class BookingFlowCubit extends Cubit<BookingFlowState> {
  BookingFlowCubit({
    required BookingFlowRepository repository,
    required EventBus eventBus,
    this.defaultPaymentChoice = 'deposit',
  }) : _repository = repository,
       _eventBus = eventBus,
       super(BookingFlowState(paymentChoice: defaultPaymentChoice));

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(BookingFlowException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = BookingFlowStrings.forAppLanguage;
    return switch (e.code) {
      'slot_taken' => s.slotTaken,
      'day_closed' => s.dayOff,
      'not_found' => s.notFound,
      _ => e.message,
    };
  }


  final BookingFlowRepository _repository;
  final EventBus _eventBus;

  /// "deposit" when the config enables the deposit option, else "onsite".
  final String defaultPaymentChoice;

  /// Starts the flow for one service/package (the host heard
  /// BookingSlotSelectionRequested from the catalog — over the bus,
  /// never by import, rule 11). Preselects the design's default day
  /// (الجمعة ٢٧).
  Future<void> startFlow({
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required int durationMin,
    required int priceEgp,
    String? rescheduleBookingId,
  }) async {
    emit(
      BookingFlowState(
        rescheduleBookingId: rescheduleBookingId,
        status: BookingFlowStatus.loading,
        serviceId: serviceId,
        packageName: packageName,
        specialistName: specialistName,
        venueName: venueName,
        durationMin: durationMin,
        priceEgp: priceEgp,
        paymentChoice: defaultPaymentChoice,
      ),
    );
    try {
      final settings = await _repository.settings();
      final availability = await _repository.availability(serviceId);
      final day = availability.defaultDay;
      emit(
        state.copyWith(
          status: BookingFlowStatus.ready,
          availability: availability,
          selectedDateId: day.dateId,
          settings: settings,
          paymentChoice: settings.depositEnabled
              ? defaultPaymentChoice
              : 'onsite',
        ),
      );
      _eventBus.emit(BookingFlowStarted(serviceId: serviceId));
    } on BookingFlowException catch (e) {
      emit(
        state.copyWith(
          status: BookingFlowStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      // Network failure or any unexpected error: never leave the
      // spinner running with no way out.
      emit(
        state.copyWith(
          status: BookingFlowStatus.failure,
          errorMessage: () =>
              BookingFlowStrings.forAppLanguage.serverUnreachable,
        ),
      );
    }
  }

  /// Retry after a failed load, with the same service and package.
  Future<void> retry() => startFlow(
    serviceId: state.serviceId,
    packageName: state.packageName,
    specialistName: state.specialistName,
    venueName: state.venueName,
    durationMin: state.durationMin,
    priceEgp: state.priceEgp,
    rescheduleBookingId: state.rescheduleBookingId,
  );

  /// Starts the flow to move an existing booking (the host heard
  /// MyBookingRescheduleRequested and calls this, rule 11). Same screens;
  /// the CTA reschedules instead of going to payment.
  Future<void> startReschedule({
    required String bookingId,
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required int durationMin,
    required int priceEgp,
  }) => startFlow(
    serviceId: serviceId,
    packageName: packageName,
    specialistName: specialistName,
    venueName: venueName,
    durationMin: durationMin,
    priceEgp: priceEgp,
    rescheduleBookingId: bookingId,
  );

  /// The تأكيد الموعد الجديد CTA in reschedule mode. A taken slot or a
  /// closed day shows the Arabic reason and reloads availability so the
  /// grid is current.
  Future<void> reschedule(String userId) async {
    final bookingId = state.rescheduleBookingId;
    final day = _selectedDay;
    final timeLabel = state.selectedTimeLabel;
    final dateLabel = selectedDateLabel;
    if (bookingId == null ||
        day == null ||
        timeLabel == null ||
        dateLabel == null ||
        state.rescheduling) {
      return;
    }
    emit(state.copyWith(rescheduling: true, errorMessage: () => null));
    try {
      await _repository.reschedule(
        userId,
        bookingId: bookingId,
        dateId: day.dateId,
        dateLabel: dateLabel,
        timeLabel: timeLabel,
      );
      emit(
        state.copyWith(
          rescheduling: false,
          status: BookingFlowStatus.rescheduled,
        ),
      );
      _eventBus.emit(
        BookingRescheduled(
          bookingId: bookingId,
          dateId: day.dateId,
          timeLabel: timeLabel,
        ),
      );
    } on BookingFlowException catch (e) {
      emit(state.copyWith(rescheduling: false, errorMessage: () => _failure(e)));
      if (e.code == 'slot_taken' || e.code == 'day_closed') {
        await _refreshAvailability();
      }
    } catch (_) {
      emit(
        state.copyWith(
          rescheduling: false,
          errorMessage: () =>
              BookingFlowStrings.forAppLanguage.serverUnreachable,
        ),
      );
    }
  }

  /// Reloads availability after a conflict and clears the stale pick.
  Future<void> _refreshAvailability() async {
    try {
      final fresh = await _repository.availability(state.serviceId);
      emit(state.copyWith(availability: fresh, selectedTimeLabel: () => null));
    } catch (_) {
      // Keep the current grid; the error message is already shown.
    }
  }

  BookingDay? get _selectedDay {
    final days = state.availability?.days;
    if (days == null) return null;
    for (final d in days) {
      if (d.dateId == state.selectedDateId) return d;
    }
    return null;
  }

  /// Picks a day on the calendar (design b4) or the strip (b5).
  void selectDay(String dateId) {
    final day = state.availability?.days
        .where((d) => d.dateId == dateId)
        .firstOrNull;
    if (day == null || day.closed) return;
    emit(
      state.copyWith(
        selectedDateId: dateId,
        selectedTimeLabel: () => null,
        selectedPeriod: () => null,
        selectedPeriodLabel: () => null,
      ),
    );
  }

  /// Picks a slot on the open day (design b5); booked slots refuse.
  void selectSlot(String timeLabel) {
    final day = _selectedDay;
    if (day == null) return;
    final slot = day.slots.where((s) => s.timeLabel == timeLabel).firstOrNull;
    if (slot == null || !slot.available) return;
    emit(
      state.copyWith(
        selectedTimeLabel: () => timeLabel,
        selectedPeriod: () => slot.period,
        selectedPeriodLabel: () => slot.periodLabel,
      ),
    );
  }

  /// The تأكيد الموعد CTA (b5 -> b6).
  void confirmSlot() {
    final day = _selectedDay;
    final timeLabel = state.selectedTimeLabel;
    if (day == null || timeLabel == null) return;
    _eventBus.emit(
      BookingSlotConfirmed(
        serviceId: state.serviceId,
        dateId: day.dateId,
        timeLabel: timeLabel,
      ),
    );
  }

  /// Chooses ادفع عربون, ادفع كامل or ادفع في المكان (design b6).
  void choosePayment(String choice) {
    if (choice != 'deposit' && choice != 'full' && choice != 'onsite') return;
    emit(state.copyWith(paymentChoice: choice));
  }

  /// The design b6 display date label, e.g. الجمعة ٢٧ نوفمبر.
  String? get selectedDateLabel {
    final day = _selectedDay;
    final availability = state.availability;
    if (day == null || availability == null) return null;
    final month = availability.monthLabel.split(' ').first;
    return '${day.weekdayLabel} ${day.dayNum} $month';
  }

  /// The display deposit (٢٥٪ rounded) — the server recomputes it
  /// authoritatively on confirm.
  int get displayDepositEgp =>
      (state.priceEgp * state.settings.depositPercent / 100).round();

  /// Loads the number the account already holds, so the confirmation screen
  /// starts filled in. Never overwrites what the customer already typed.
  Future<void> loadCustomerPhone(String userId) async {
    if (state.customerPhone.isNotEmpty) return;
    try {
      final phone = await _repository.customerPhone(userId);
      if (isClosed || phone == null || phone.trim().isEmpty) return;
      if (state.customerPhone.isNotEmpty) return;
      emit(state.copyWith(customerPhone: phone, profilePhone: phone));
    } catch (_) {
      // The field stays empty and the customer types the number; a profile
      // read that failed is not a reason to block the booking.
    }
  }

  /// The number the customer is typing on the confirmation screen.
  void setCustomerPhone(String value) {
    if (value == state.customerPhone) return;
    emit(state.copyWith(customerPhone: value));
  }

  /// The ادفع العربون وأكد CTA (design b6). On success the confirmed
  /// booking lands in state and BookingConfirmed leaves on the bus.
  /// The user dismissed the confirmation; the host closes the flow.
  void finish() => _eventBus.emit(const BookingFlowFinished());

  Future<void> confirm(String userId) async {
    final day = _selectedDay;
    final timeLabel = state.selectedTimeLabel;
    final dateLabel = selectedDateLabel;
    if (day == null || timeLabel == null || dateLabel == null) return;
    // A booking with no number is a booking the venue cannot use: the clinic
    // has no one to call, and nothing else in the app asks for it.
    final s = BookingFlowStrings.forAppLanguage;
    final typed = state.customerPhone.trim();
    final phone = normalizeCustomerPhone(typed);
    if (phone == null) {
      emit(
        state.copyWith(
          errorMessage: () => typed.isEmpty ? s.phoneRequired : s.phoneInvalid,
        ),
      );
      return;
    }
    emit(state.copyWith(confirming: true, errorMessage: () => null));
    try {
      // A number the account did not hold is kept there too, so the next
      // booking is filled in and the profile matches what the venue was told.
      if (phone != state.profilePhone) {
        await _repository.saveCustomerPhone(userId, phone);
        emit(state.copyWith(profilePhone: phone, customerPhone: phone));
      }
      final booking = await _repository.confirm(
        userId,
        serviceId: state.serviceId,
        packageName: state.packageName,
        specialistName: state.specialistName,
        venueName: state.venueName,
        dateId: day.dateId,
        dateLabel: dateLabel,
        timeLabel: timeLabel,
        durationMin: state.durationMin,
        priceEgp: state.priceEgp,
        paymentChoice: state.paymentChoice,
        startsAt: bookingStartsAtIso(
          dateId: day.dateId,
          timeLabel: timeLabel,
          period:
              day.slots
                  .where((s) => s.timeLabel == timeLabel)
                  .map((s) => s.period)
                  .firstOrNull ??
              '',
        ),
      );
      emit(
        state.copyWith(
          confirming: false,
          confirmed: booking,
          status: BookingFlowStatus.confirmed,
        ),
      );
      _eventBus.emit(
        BookingConfirmed(
          bookingId: booking.id,
          payNowEgp: booking.payNowEgp,
          paymentChoice: booking.paymentChoice,
          remainingEgp: booking.remainingEgp,
          userId: userId,
          serviceName: booking.serviceName,
          specialistName: booking.specialistName,
          venueName: booking.venueName,
          dateLabel: booking.dateLabel,
          timeLabel: booking.timeLabel,
        ),
      );
    } on BookingFlowException catch (e) {
      emit(state.copyWith(confirming: false, errorMessage: () => _failure(e)));
      if (e.code == 'slot_taken' || e.code == 'day_closed') {
        await _refreshAvailability();
      }
    } catch (_) {
      emit(
        state.copyWith(
          confirming: false,
          errorMessage: () =>
              BookingFlowStrings.forAppLanguage.serverUnreachable,
        ),
      );
    }
  }
}
