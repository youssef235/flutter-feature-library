import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_flow_config.dart';
import 'domain/repositories/booking_flow_repository.dart';
import 'data/repositories/fake_booking_flow_repository.dart';
import 'presentation/cubit/booking_flow_cubit.dart';
import 'presentation/screens/booking_calendar_screen.dart';

/// The `booking_flow` feature module: the booking template's calendar,
/// slot picker and confirmation (designs b4-b6), ready to drop into
/// any host app.
///
/// Inject [SpringBootBookingFlowRepository] to run against the
/// platform backend; the default [FakeBookingFlowRepository] keeps the
/// feature fully usable offline. The confirmed booking leaves as
/// BookingConfirmed on the bus — حجوزاتي picks it up over the wire,
/// never by import (rule 11).
final class BookingFlowFeature extends FeatureModule {
  BookingFlowFeature({
    BookingFlowRepository? repository,
    this.config = const BookingFlowConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-flow';

  /// The mounted configuration; defaults match module.yaml.
  final BookingFlowConfig config;

  /// The account confirming bookings; hosts pass the signed-in
  /// user's id.
  String userId;

  final BookingFlowRepository? _repositoryOverride;
  late final BookingFlowRepository _repository;
  late final BookingFlowCubit _cubit;

  /// The live cubit, available after [init].
  BookingFlowCubit get cubit => _cubit;

  @override
  String get id => 'booking_flow';

  @override
  String get title => 'Booking Flow';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeBookingFlowRepository();
    _cubit = BookingFlowCubit(
      repository: _repository,
      eventBus: context.eventBus,
      defaultPaymentChoice: config.depositOptionEnabled ? 'deposit' : 'onsite',
    );
  }

  /// Entry point for hosts: the host listens for the catalog's
  /// BookingSlotSelectionRequested on the bus and calls this (rule 11:
  /// the flow never imports the catalog).
  Future<void> startFlow({
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required int durationMin,
    required int priceEgp,
  }) => _cubit.startFlow(
    serviceId: serviceId,
    packageName: packageName,
    specialistName: specialistName,
    venueName: venueName,
    durationMin: durationMin,
    priceEgp: priceEgp,
  );

  /// Entry point for hosts: moves an existing booking (rule 11: the host
  /// maps MyBookingRescheduleRequested onto this).
  Future<void> startReschedule({
    required String bookingId,
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required int durationMin,
    required int priceEgp,
  }) => _cubit.startReschedule(
    bookingId: bookingId,
    serviceId: serviceId,
    packageName: packageName,
    specialistName: specialistName,
    venueName: venueName,
    durationMin: durationMin,
    priceEgp: priceEgp,
  );

  /// Host calls this when the signed-in user changes, so screens built
  /// afterwards act for the right account.
  void onUserSignedIn(String id) => userId = id;

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: BookingCalendarScreen(config: config, userId: userId),
    ),
  };

  /// Releases the cubit.
  void dispose() => _cubit.close();
}
