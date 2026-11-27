import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_chat_config.dart';
import 'data/repositories/fake_booking_chat_repository.dart';
import 'domain/repositories/booking_chat_repository.dart';
import 'presentation/cubit/booking_chat_cubit.dart';
import 'presentation/screens/booking_chat_screen.dart';

/// The `booking_chat` feature module: استفسار (design bookings/bo2).
/// Entry point [loadFor]; emits BookingChatMessageSent (rule 11).
final class BookingChatFeature extends FeatureModule {
  BookingChatFeature({
    BookingChatRepository? repository,
    this.config = const BookingChatConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-chat';

  final BookingChatConfig config;

  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  final BookingChatRepository? _repositoryOverride;
  late final BookingChatCubit _cubit;

  BookingChatCubit get cubit => _cubit;

  @override
  String get id => 'booking_chat';

  @override
  String get title => 'Booking Chat';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _cubit = BookingChatCubit(
      repository: _repositoryOverride ?? FakeBookingChatRepository(),
      eventBus: context.eventBus,
    );
  }

  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: BookingChatScreen(config: config, userId: userId),
    ),
  };

  void dispose() => _cubit.close();
}
