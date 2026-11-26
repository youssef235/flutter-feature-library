part of 'my_bookings_cubit.dart';

enum MyBookingsStatus { loading, ready, failure }

/// Immutable view model for حجوزاتي and the detail.
final class MyBookingsState {
  const MyBookingsState({
    this.status = MyBookingsStatus.loading,
    this.bookings = const [],
    this.tab = MyBookingsTab.upcoming,
    this.detail,
    this.detailStatus = MyBookingsStatus.loading,
    this.canceling = false,
    this.errorMessage,
  });

  final MyBookingsStatus status;
  final List<MyBooking> bookings;
  final MyBookingsTab tab;
  final MyBooking? detail;
  final MyBookingsStatus detailStatus;
  final bool canceling;
  final String? errorMessage;

  /// The bookings on the selected tab.
  List<MyBooking> get visible =>
      bookings.where((b) => b.tab == tab).toList(growable: false);

  int countOf(MyBookingsTab t) => bookings.where((b) => b.tab == t).length;

  MyBookingsState copyWith({
    MyBookingsStatus? status,
    List<MyBooking>? bookings,
    MyBookingsTab? tab,
    MyBooking? detail,
    MyBookingsStatus? detailStatus,
    bool? canceling,
    String? Function()? errorMessage,
  }) =>
      MyBookingsState(
        status: status ?? this.status,
        bookings: bookings ?? this.bookings,
        tab: tab ?? this.tab,
        detail: detail ?? this.detail,
        detailStatus: detailStatus ?? this.detailStatus,
        canceling: canceling ?? this.canceling,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
