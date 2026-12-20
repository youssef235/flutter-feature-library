import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'data/repositories/fake_my_bookings_repository.dart';
import 'domain/repositories/my_bookings_repository.dart';
import 'my_bookings_config.dart';
import 'presentation/cubit/my_bookings_cubit.dart';
import 'presentation/screens/my_bookings_screen.dart';

/// The `my_bookings` feature module: حجوزاتي and the booking detail
/// (designs bookings/b7-b8). Inject [SpringBootMyBookingsRepository] to
/// run against the backend; the default fake works offline. Reschedule
/// and rebook leave as events — the host wires them to the flow.
final class MyBookingsFeature extends FeatureModule {
  MyBookingsFeature({
    MyBookingsRepository? repository,
    this.config = const MyBookingsConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/my-bookings';

  final MyBookingsConfig config;

  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  /// The host's way into تذكيرات المواعيد: the list draws the bell only when
  /// a host set this (rule 11 - the list never imports the reminders).
  VoidCallback? onReminders;

  final MyBookingsRepository? _repositoryOverride;
  late final MyBookingsRepository _repository;
  late final MyBookingsCubit _cubit;

  MyBookingsCubit get cubit => _cubit;

  @override
  String get id => 'my_bookings';

  @override
  String get title => 'My Bookings';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeMyBookingsRepository();
    _cubit = MyBookingsCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts: loads the user's bookings.
  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: MyBookingsScreen(
        config: config,
        userId: userId,
        onReminders: () => onReminders?.call(),
      ),
    ),
  };

  /// Releases the cubit.
  void dispose() => _cubit.close();
}
