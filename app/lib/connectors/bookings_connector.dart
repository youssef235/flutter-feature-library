import 'package:app_core/app_core.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:material_ui/material_ui.dart' show NavigatorState;

import 'connector.dart';

/// Host wiring for the bookings template's features.
///
/// Rule 11: booking features never import each other, so the host maps their
/// events onto each other's incoming contracts. The mapping is the one
/// `main.dart` wired inline for the platform app, moved here unchanged so a
/// generated bookings app gets it from the same engine. Every partner is
/// optional: a missing feature's part is skipped and nothing throws.
final class BookingsConnector extends Connector {
  BookingsConnector({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
    required this.navigator,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;
  final String? Function() sessionUserId;

  /// The host navigator, or null before it exists.
  final NavigatorState? Function() navigator;

  @override
  String get id => 'bookings';

  /// Mounted whenever the booking catalog is composed; every other feature
  /// is optional.
  @override
  Set<String> get requires => const {'booking_catalog'};

  T? _feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;

  @override
  void mount() {
    // The loaded upcoming bookings feed the reminders screen.
    eventBus.on<MyBookingsLoaded>().listen((event) {
      _feature<BookingRemindersFeature>()?.cubit.setUpcoming([
        for (final u in event.upcoming)
          UpcomingReminder(title: u.title, whenLabel: u.whenLabel),
      ]);
    });
    // A confirmed booking refreshes حجوزاتي.
    eventBus.on<BookingConfirmed>().listen((_) {
      final my = _feature<MyBookingsFeature>();
      my?.loadFor(my.userId);
    });
    // A moved booking refreshes حجوزاتي (the open detail follows the list).
    eventBus.on<BookingRescheduled>().listen((_) {
      final my = _feature<MyBookingsFeature>();
      my?.loadFor(my.userId);
    });
    // The catalog's اختار الموعد request starts the flow over the bus and
    // opens the wizard; the two features never import each other.
    eventBus.on<BookingSlotSelectionRequested>().listen((event) {
      _feature<BookingFlowFeature>()?.startFlow(
        serviceId: event.serviceId,
        packageName: event.packageName,
        specialistName: event.specialistName ?? 'أي أخصائي متاح',
        venueName: event.venueName,
        durationMin: event.durationMin,
        priceEgp: event.priceEgp,
      );
      navigator()?.pushNamed(BookingFlowFeature.homeRoute);
    });
    // إعادة جدولة in حجوزاتي: same calendar and slot screens, in reschedule
    // mode.
    eventBus.on<MyBookingRescheduleRequested>().listen((event) {
      _feature<BookingFlowFeature>()?.startReschedule(
        bookingId: event.bookingId,
        serviceId: event.serviceId,
        packageName: event.packageName,
        specialistName: event.specialistName,
        venueName: event.venueName,
        durationMin: event.durationMin,
        priceEgp: event.priceEgp,
      );
      navigator()?.pushNamed(BookingFlowFeature.homeRoute);
    });
    // Bookings home controls (tabs, avatar, search) -> the matching feature
    // route; the catalog only emits the request.
    eventBus.on<BookingNavRequested>().listen((event) {
      final route = switch (event.destination) {
        BookingNavDestination.myBookings => MyBookingsFeature.homeRoute,
        // The profile is optional: without it the avatar has nowhere to go
        // and the tap does nothing (never a crash on an unknown route).
        BookingNavDestination.profile =>
          features.any((f) => f.id == 'profile') ? '/profile' : null,
        BookingNavDestination.search => BookingSearchFeature.homeRoute,
      };
      if (route != null) navigator()?.pushNamed(route);
    });
    // قيّم on a past booking opens the rating screen for that booking.
    eventBus.on<MyBookingRateRequested>().listen((event) {
      _feature<BookingRatingFeature>()?.startReview(
        ReviewTarget(
          bookingId: event.bookingId,
          title: event.title,
          subtitle: event.subtitle,
        ),
      );
      navigator()?.pushNamed(BookingRatingFeature.homeRoute);
    });
    eventBus.on<BookingFlowFinished>().listen((_) {
      navigator()?.popUntil(
        (route) =>
            route.isFirst ||
            (route.settings.name?.startsWith('/preview/') ?? false) ||
            route.settings.name == '/booking-home' ||
            route.settings.name == '/my-bookings',
      );
    });
  }

  /// The bookings group's per-user data (same set as main.dart's group, plus
  /// the flow and rating sign-in hooks).
  @override
  void loadFor(String uid) {
    _feature<BookingBranchesFeature>()?.load();
    _feature<BookingChatFeature>()?.loadFor(uid);
    _feature<BookingRemindersFeature>()?.loadFor(uid);
    _feature<MyBookingsFeature>()?.loadFor(uid);
    _feature<BookingFlowFeature>()?.onUserSignedIn(uid);
    _feature<BookingRatingFeature>()?.onUserSignedIn(uid);
  }

  @override
  String? get entryFeatureId => 'booking_catalog';

  @override
  void ensureEntryLoaded() {
    final catalog = _feature<BookingCatalogFeature>();
    if (catalog == null) return;
    if (catalog.cubit.state.status != BookingCatalogStatus.ready) {
      catalog.load();
    }
  }
}
