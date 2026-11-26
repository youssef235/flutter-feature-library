import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_search_config.dart';
import 'data/repositories/fake_booking_search_repository.dart';
import 'domain/repositories/booking_search_repository.dart';
import 'presentation/cubit/booking_search_cubit.dart';
import 'presentation/screens/booking_search_screen.dart';

/// The `booking_search` feature module: البحث (design bookings/b11). The
/// host listens for BookingSearchVenueSelected (rule 11).
final class BookingSearchFeature extends FeatureModule {
  BookingSearchFeature({
    BookingSearchRepository? repository,
    this.config = const BookingSearchConfig(),
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-search';

  final BookingSearchConfig config;

  final BookingSearchRepository? _repositoryOverride;
  late final BookingSearchCubit _cubit;

  BookingSearchCubit get cubit => _cubit;

  @override
  String get id => 'booking_search';

  @override
  String get title => 'Booking Search';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _cubit = BookingSearchCubit(
        repository: _repositoryOverride ?? FakeBookingSearchRepository(),
        eventBus: context.eventBus);
  }

  /// Host entry point: open the screen with a query already searched.
  Future<void> searchFor(String query) => _cubit.searchFor(query);

  @override
  Map<String, WidgetBuilder> get routes => {
        homeRoute: (_) => BlocProvider.value(
            value: _cubit, child: BookingSearchScreen(config: config)),
      };

  void dispose() => _cubit.close();
}
