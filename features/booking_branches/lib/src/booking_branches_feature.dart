import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_branches_config.dart';
import 'data/repositories/fake_booking_branches_repository.dart';
import 'domain/repositories/booking_branches_repository.dart';
import 'presentation/cubit/booking_branches_cubit.dart';
import 'presentation/screens/booking_branches_screen.dart';

/// The `booking_branches` feature module: الفروع على الخريطة (design
/// bookings/bo1). The host maps BookingBranchBookRequested to the flow
/// and BookingBranchDirectionsRequested to a maps launcher (rule 11).
final class BookingBranchesFeature extends FeatureModule {
  BookingBranchesFeature({
    BookingBranchesRepository? repository,
    this.config = const BookingBranchesConfig(),
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-branches';

  final BookingBranchesConfig config;

  final BookingBranchesRepository? _repositoryOverride;
  late final BookingBranchesCubit _cubit;

  BookingBranchesCubit get cubit => _cubit;

  @override
  String get id => 'booking_branches';

  @override
  String get title => 'Booking Branches';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _cubit = BookingBranchesCubit(
      repository: _repositoryOverride ?? FakeBookingBranchesRepository(),
      eventBus: context.eventBus,
    );
  }

  void load() => _cubit.load();

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: BookingBranchesScreen(config: config),
    ),
  };

  void dispose() => _cubit.close();
}
