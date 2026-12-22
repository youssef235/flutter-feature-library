import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_rating_config.dart';
import 'data/repositories/fake_booking_rating_repository.dart';
import 'domain/entities/review.dart';
import 'domain/repositories/booking_rating_repository.dart';
import 'presentation/cubit/booking_rating_cubit.dart';
import 'presentation/screens/booking_rating_screen.dart';

/// The `booking_rating` feature module: تقييم الحجز (design bookings/b10).
/// The host calls [startReview] and listens for BookingReviewSubmitted /
/// BookingReviewSkipped (rule 11). The tip is recorded, never charged.
final class BookingRatingFeature extends FeatureModule {
  BookingRatingFeature({
    BookingRatingRepository? repository,
    this.config = const BookingRatingConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/booking-rating';

  final BookingRatingConfig config;
  String userId;

  final BookingRatingRepository? _repositoryOverride;
  late final BookingRatingCubit _cubit;

  BookingRatingCubit get cubit => _cubit;

  @override
  String get id => 'booking_rating';

  @override
  String get title => 'Booking Rating';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _cubit = BookingRatingCubit(
      repository: _repositoryOverride ?? FakeBookingRatingRepository(),
      eventBus: context.eventBus,
    );
  }

  void startReview(ReviewTarget target) {
    _cubit.startReview(target);
    // A booking the customer already rated opens on their review and the
    // owner's reply, not on an empty form.
    _cubit.loadMine(userId);
  }

  /// Host calls this when the signed-in user changes, so screens built
  /// afterwards act for the right account.
  void onUserSignedIn(String id) => userId = id;

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: BookingRatingScreen(
        config: config,
        userId: userId,
        // A rating opened by its own link has nothing under it to pop to: the
        // host hears the close and takes the customer back.
        onClose: () {
          final navigator = Navigator.of(context);
          if (navigator.canPop()) {
            navigator.pop();
          } else {
            _cubit.closeScreen();
          }
        },
      ),
    ),
  };

  void dispose() => _cubit.closeScreen();
}
