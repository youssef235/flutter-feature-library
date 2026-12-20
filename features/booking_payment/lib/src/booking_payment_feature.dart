import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_payment_config.dart';
import 'data/repositories/fake_booking_payment_repository.dart';
import 'domain/repositories/booking_payment_repository.dart';
import 'presentation/cubit/booking_payment_cubit.dart';
import 'presentation/screens/booking_payment_screen.dart';

/// The `booking_payment` feature module: the appointment deposit, paid online
/// through the app owner's Paymob setup.
///
/// Inject [SpringBootBookingPaymentRepository] to run against the platform
/// backend. The fake keeps the screen walkable offline, and it is what the
/// preview uses until the backend's booking-intent route is live.
final class BookingPaymentFeature extends FeatureModule {
  BookingPaymentFeature({
    BookingPaymentRepository? repository,
    this.config = const BookingPaymentConfig(),
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-payment';

  final BookingPaymentConfig config;
  final BookingPaymentRepository? _repositoryOverride;

  late final BookingPaymentCubit _cubit;

  /// The live cubit, available after [init].
  BookingPaymentCubit get cubit => _cubit;

  @override
  String get id => 'booking_payment';

  @override
  String get title => 'Booking Payment';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _cubit = BookingPaymentCubit(
      repository:
          _repositoryOverride ?? FakeBookingPaymentRepository(amountMinor: 0),
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts, right after the booking is confirmed.
  void loadFor(
    String userId, {
    required String bookingNumber,
    required int payNowEgp,
    int remainingEgp = 0,
    String serviceName = '',
    String specialistName = '',
    String venueName = '',
    String dateLabel = '',
    String timeLabel = '',
  }) {
    // The fake stands in for the server: it answers with the deposit the
    // confirmed booking carries, so the preview walks the same screen the
    // backend will drive. The real repository never receives an amount.
    final repository = _cubit.repository;
    if (repository is FakeBookingPaymentRepository) {
      repository.bindAmount(payNowEgp * 100);
    }
    _cubit.loadFor(
      userId,
      bookingNumber: bookingNumber,
      payNowEgp: payNowEgp,
      remainingEgp: remainingEgp,
      serviceName: serviceName,
      specialistName: specialistName,
      venueName: venueName,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
    );
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: const BookingPaymentScreen(),
    ),
  };
}
