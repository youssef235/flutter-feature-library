import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/my_booking.dart';
import '../../domain/repositories/my_bookings_repository.dart';
import '../../my_bookings_events.dart';
import '../../my_bookings_strings.dart';

part 'my_bookings_state.dart';

/// Coordinates حجوزاتي (b7) and the detail (b8). Pure UI + events
/// (rule 12): reschedule and rebook leave as events for the host.
final class MyBookingsCubit extends Cubit<MyBookingsState> {
  MyBookingsCubit({
    required MyBookingsRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const MyBookingsState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(MyBookingsException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = MyBookingsStrings.forAppLanguage;
    return switch (e.code) {
      'not_cancelable' => s.cannotCancel,
      final code when code.endsWith('not_found') => s.notFound,
      _ => e.message,
    };
  }


  final MyBookingsRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// The customer whose bookings are open, so a refresh can re-read them.
  String? _userId;

  Future<void> loadFor(String userId) async {
    _userId = userId;
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: MyBookingsStatus.loading));
    try {
      final items = await _repository.list(userId);
      // An open detail follows the fresh list (e.g. after a reschedule).
      final open = state.detail;
      final fresh = open == null
          ? null
          : items.where((b) => b.id == open.id).firstOrNull;
      emit(
        state.copyWith(
          status: MyBookingsStatus.ready,
          bookings: items,
          detail: fresh,
          errorMessage: () => null,
        ),
      );
      _eventBus.emit(
        MyBookingsLoaded(
          upcoming: items
              .where((b) => b.tab == MyBookingsTab.upcoming)
              .map(
                (b) => UpcomingBookingSummary(
                  title: '${b.serviceName} — ${b.specialistName}',
                  whenLabel: b.whenLabel,
                ),
              )
              .toList(growable: false),
        ),
      );
    } on MyBookingsException catch (e) {
      emit(
        state.copyWith(
          status: MyBookingsStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Re-reads the bookings without blanking the list: a booking made on
  /// another device (or cancelled by the venue) shows up when the tab comes
  /// back to the front. A failure keeps the list the customer is reading.
  Future<void> refresh() async {
    final userId = _userId;
    if (userId == null) return;
    if (state.status != MyBookingsStatus.ready) return loadFor(userId);
    try {
      final items = await _repository.list(userId);
      if (isClosed) return;
      final open = state.detail;
      final fresh = open == null
          ? null
          : items.where((b) => b.id == open.id).firstOrNull;
      emit(
        state.copyWith(
          status: MyBookingsStatus.ready,
          bookings: items,
          detail: fresh,
          errorMessage: () => null,
        ),
      );
    } catch (_) {
      // Keep the list; the next pull tries again.
    }
  }

  void selectTab(MyBookingsTab tab) => emit(state.copyWith(tab: tab));

  Future<void> openDetail(String userId, String bookingId) async {
    _retryLoad = () => openDetail(userId, bookingId);
    emit(state.copyWith(detailStatus: MyBookingsStatus.loading));
    try {
      final booking = await _repository.detail(userId, bookingId);
      emit(
        state.copyWith(
          detail: booking,
          detailStatus: MyBookingsStatus.ready,
          errorMessage: () => null,
        ),
      );
      _eventBus.emit(MyBookingOpened(bookingId: bookingId));
    } on MyBookingsException catch (e) {
      emit(
        state.copyWith(
          detailStatus: MyBookingsStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// إلغاء الحجز: cancels on the server, then refreshes the list.
  Future<void> cancel(String userId, String bookingId) async {
    emit(state.copyWith(canceling: true));
    try {
      final canceled = await _repository.cancel(userId, bookingId);
      final items = await _repository.list(userId);
      emit(
        state.copyWith(
          canceling: false,
          detail: canceled,
          bookings: items,
          errorMessage: () => null,
        ),
      );
      _eventBus.emit(MyBookingCanceled(bookingId: bookingId));
    } on MyBookingsException catch (e) {
      emit(state.copyWith(canceling: false, errorMessage: () => _failure(e)));
    }
  }

  MyBooking? _find(String bookingId) {
    if (state.detail?.id == bookingId) return state.detail;
    return state.bookings.where((b) => b.id == bookingId).firstOrNull;
  }

  /// إعادة جدولة: hands the booking to the host, which starts the flow.
  void requestReschedule(String bookingId) {
    final b = _find(bookingId);
    if (b == null || !b.reschedulable) return;
    _eventBus.emit(
      MyBookingRescheduleRequested(
        bookingId: b.id,
        serviceId: b.serviceId,
        packageName: b.serviceName,
        specialistName: b.specialistName,
        venueName: b.venueName,
        durationMin: b.durationMin,
        priceEgp: b.totalEgp,
      ),
    );
  }

  /// قيّم: hands a past booking to the host, which opens the rating.
  void requestRate(String bookingId) {
    final b = _find(bookingId);
    // A finished booking opens the rating screen whether or not it was rated:
    // a rated one opens on the review already written and the owner's reply.
    // A booking still to come, or one that was changed, has nothing to open.
    if (b == null || b.status != 'completed' || b.note != null) return;
    _eventBus.emit(
      MyBookingRateRequested(
        bookingId: b.id,
        title: b.serviceName,
        subtitle: '${b.specialistName} — ${b.whenLabel}',
      ),
    );
  }

  void requestRebook(String bookingId) =>
      _eventBus.emit(MyBookingRebookRequested(bookingId: bookingId));
}
