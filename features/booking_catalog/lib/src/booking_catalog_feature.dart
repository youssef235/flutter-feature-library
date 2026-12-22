import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_catalog_config.dart';
import 'domain/repositories/booking_catalog_repository.dart';
import 'data/repositories/fake_booking_catalog_repository.dart';
import 'presentation/cubit/booking_catalog_cubit.dart';
import 'presentation/screens/booking_home_screen.dart';

/// The `booking_catalog` feature module: the bookings template's home,
/// service detail and specialist profile (designs bookings/b1-b3),
/// ready to drop into any host app.
///
/// Inject [SpringBootBookingCatalogRepository] to run against the
/// platform backend; the default [FakeBookingCatalogRepository] keeps
/// the feature fully usable offline. Booking steps leave as events on
/// the bus — never by import (rule 11).
///
/// Mount-time behavior is set through [BookingCatalogConfig] (rule 9),
/// never by editing feature code.
final class BookingCatalogFeature extends FeatureModule
    implements ProfileAwareFeature {
  BookingCatalogFeature({
    BookingCatalogRepository? repository,
    this.config = const BookingCatalogConfig(),
    this.clock,
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-home';

  /// The mounted configuration; defaults match module.yaml.
  final BookingCatalogConfig config;

  /// The clock the home greeting reads. Null is the device clock, which is
  /// what the app uses; a test pins it so a golden does not depend on the hour
  /// the test happened to run at (صباح الخير before noon, مساء الخير after).
  final DateTime Function()? clock;

  /// The signed-in user's display name for the greeting; the host sets it
  /// (rule 11: the feature never imports auth).
  final ValueNotifier<String?> userName = ValueNotifier<String?>(null);

  final BookingCatalogRepository? _repositoryOverride;
  late final BookingCatalogRepository _repository;
  late final BookingCatalogCubit _cubit;

  /// The live cubit, available after [init].
  BookingCatalogCubit get cubit => _cubit;

  @override
  String get id => 'booking_catalog';

  @override
  String get title => 'Booking Catalog';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeBookingCatalogRepository();
    _cubit = BookingCatalogCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// False when the app has no profile screen: the home's avatar is then a
  /// plain avatar, not a button that goes nowhere. The host sets it from the
  /// composition it built (rule 11: the catalog never asks who else exists).
  @override
  bool profileEnabled = true;

  /// Entry point for hosts: loads the home bundle.
  void load() => _cubit.load();

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: BookingHomeScreen(
        config: config,
        userName: userName,
        clock: clock,
        profileEnabled: profileEnabled,
      ),
    ),
  };
}
