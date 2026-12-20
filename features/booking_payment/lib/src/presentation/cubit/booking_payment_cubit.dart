import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_payment_events.dart';
import '../../domain/entities/deposit_intent.dart';
import '../../domain/repositories/booking_payment_repository.dart';

part 'booking_payment_state.dart';

/// Coordinates the deposit screen. The amount shown and charged is the
/// server's own figure for the confirmed booking; the cubit compares the
/// intent the server created against it and refuses to sit on a charge the
/// two disagree about.
final class BookingPaymentCubit extends Cubit<BookingPaymentState> {
  BookingPaymentCubit({
    required BookingPaymentRepository repository,
    required EventBus eventBus,
    Duration pollInterval = const Duration(milliseconds: 2500),
    Duration pollTimeout = const Duration(seconds: 90),
  }) : _repository = repository,
       _eventBus = eventBus,
       _pollInterval = pollInterval,
       _pollTimeout = pollTimeout,
       super(const BookingPaymentState());

  final BookingPaymentRepository _repository;

  /// The repository this screen talks to; the host inspects it to point the
  /// preview fake at the booking's own deposit.
  BookingPaymentRepository get repository => _repository;
  final EventBus _eventBus;
  final Duration _pollInterval;
  final Duration _pollTimeout;

  String? _userId;
  var _stopPolling = false;

  /// Entry point for hosts, right after the booking is confirmed: the deposit
  /// and the rest come from that confirmation, not from this screen.
  Future<void> loadFor(
    String userId, {
    required String bookingNumber,
    required int payNowEgp,
    int remainingEgp = 0,
    String serviceName = '',
    String specialistName = '',
    String venueName = '',
    String dateLabel = '',
    String timeLabel = '',
  }) async {
    _userId = userId;
    _stopPolling = true;
    emit(
      BookingPaymentState(
        bookingNumber: bookingNumber,
        payNowEgp: payNowEgp,
        remainingEgp: remainingEgp,
        serviceName: serviceName,
        specialistName: specialistName,
        venueName: venueName,
        dateLabel: dateLabel,
        timeLabel: timeLabel,
        status: payNowEgp > 0
            ? BookingPaymentStatus.ready
            : BookingPaymentStatus.nothingToPay,
      ),
    );
  }

  /// «شوف حجوزاتي»: the booking exists, so hand the customer to the list the
  /// host owns.
  void done() =>
      _eventBus.emit(BookingDepositDone(bookingNumber: state.bookingNumber));

  /// «ضبط التذكير»: the booking is paid, the host owns the reminder screen.
  void reminders() => _eventBus.emit(
    BookingDepositRemindersRequested(bookingNumber: state.bookingNumber),
  );

  /// The pay tap: create the intent and start reading it back. Nothing is
  /// claimed as paid until the server says PAID.
  Future<void> pay() async {
    final userId = _userId;
    if (userId == null ||
        state.paying ||
        state.status == BookingPaymentStatus.nothingToPay) {
      return;
    }
    _stopPolling = false;
    emit(
      state.copyWith(
        status: BookingPaymentStatus.creating,
        intent: () => null,
        errorMessage: () => null,
      ),
    );
    try {
      final intent = await _repository.createDepositIntent(
        userId,
        bookingNumber: state.bookingNumber,
      );
      if (isClosed) return;
      // The server's figure is the only amount this screen may charge. A
      // different one means the two sides disagree about the booking, and
      // paying it would take the wrong money.
      if (intent.amountMinor != state.payNowEgp * 100) {
        emit(
          state.copyWith(
            status: BookingPaymentStatus.amountMismatch,
            intent: () => intent,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          intent: () => intent,
          status: BookingPaymentStatus.waiting,
        ),
      );
      _eventBus.emit(
        BookingDepositCheckoutRequested(intent.checkoutUrl, intent.id),
      );
      unawaited(_poll(userId));
    } on BookingPaymentException catch (e) {
      if (isClosed) return;
      // The server says this booking has no deposit (AMOUNT_INVALID): that is
      // an answer, not a failure, and the gateway is never opened for it.
      emit(
        state.copyWith(
          status: e.code == 'amount_invalid'
              ? BookingPaymentStatus.nothingToPay
              : BookingPaymentStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// The customer closed the gateway: stop asking. The intent keeps its last
  /// known state; nothing is invented.
  void stopPolling() {
    _stopPolling = true;
    if (state.status == BookingPaymentStatus.waiting) {
      emit(state.copyWith(status: BookingPaymentStatus.ready));
    }
  }

  Future<void> _poll(String userId) async {
    final started = DateTime.now();
    while (!isClosed && !_stopPolling) {
      final current = state.intent;
      if (current == null || current.isFinal) return;
      if (DateTime.now().difference(started) >= _pollTimeout) {
        emit(state.copyWith(status: BookingPaymentStatus.timedOut));
        return;
      }
      await Future<void>.delayed(_pollInterval);
      if (isClosed || _stopPolling) return;
      try {
        final next = await _repository.intent(userId, current.id);
        if (isClosed) return;
        emit(state.copyWith(intent: () => next));
        if (next.isPaid) {
          _eventBus.emit(
            BookingDepositPaid(
              bookingNumber: state.bookingNumber,
              amountMinor: next.amountMinor,
              intentId: next.id,
            ),
          );
          emit(state.copyWith(status: BookingPaymentStatus.paid));
          return;
        }
        if (next.isFinal) {
          emit(state.copyWith(status: BookingPaymentStatus.failed));
          return;
        }
      } on BookingPaymentException catch (e) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: BookingPaymentStatus.failure,
            errorMessage: () => e.message,
          ),
        );
        return;
      }
    }
  }
}
