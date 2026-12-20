import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_reminders_config.dart';
import 'data/repositories/fake_booking_reminders_repository.dart';
import 'domain/repositories/booking_reminders_repository.dart';
import 'presentation/cubit/booking_reminders_cubit.dart';
import 'presentation/screens/booking_reminders_screen.dart';

/// The `booking_reminders` feature module: تذكيرات المواعيد (design
/// bookings/b9). Inject [SpringBootBookingRemindersRepository] for the
/// backend; the default fake works offline. The host feeds the upcoming
/// bookings through [setUpcoming] (rule 11).
final class BookingRemindersFeature extends FeatureModule {
  BookingRemindersFeature({
    BookingRemindersRepository? repository,
    this.config = const BookingRemindersConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-reminders';

  final BookingRemindersConfig config;

  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  final BookingRemindersRepository? _repositoryOverride;
  late final KeyValueStore _storage;
  late final BookingRemindersCubit _cubit;

  BookingRemindersCubit get cubit => _cubit;

  @override
  String get id => 'booking_reminders';

  @override
  String get title => 'Booking Reminders';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _storage = context.storage;
    _cubit = BookingRemindersCubit(
      repository:
          _repositoryOverride ??
          FakeBookingRemindersRepository(storage: context.storage),
      eventBus: context.eventBus,
    );
  }

  /// Where the preview keeps the switches between reloads.
  KeyValueStore get storage => _storage;

  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: BookingRemindersScreen(config: config, userId: userId),
    ),
  };

  void dispose() => _cubit.close();
}
