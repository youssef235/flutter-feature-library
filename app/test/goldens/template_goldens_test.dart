/// Goldens for the restaurant and bookings compositions.
///
/// The features are shared across templates, so a store-only golden set would
/// miss a change in the booking screens.
///
/// The restaurant composition is not here yet: its home renders the error
/// state without the restaurant connector wiring, so a golden of it would pin
/// a broken screen. It goes in when that wiring is composed. These compose the same
/// feature modules the presets list (app/lib/presets), with their own fakes,
/// and render the screens a customer sees.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_app.dart';
import 'package:banna_app/host/generated_config.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_support/feature_support.dart';
import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_test/flutter_test.dart';

import 'golden_support.dart';

/// The preset's own feature list (app/lib/presets/presets.g.dart).
List<FeatureModule> _restaurantFeatures(FeatureContext ctx) => <FeatureModule>[
  AuthFeature()..init(ctx),
  CatalogFeature()..init(ctx),
  CartFeature()..init(ctx),
  OrdersFeature()..init(ctx),
  FavoritesFeature()..init(ctx),
  RatingFeature()..init(ctx),
  AddressesFeature()..init(ctx),
  CouponsFeature()..init(ctx),
  LoyaltyFeature()..init(ctx),
  SupportFeature()..init(ctx),
  ProfileFeature()..init(ctx),
];

/// One fixed evening, so a time-of-day greeting cannot move a golden.
DateTime _fixedEvening() => DateTime(2026, 1, 1, 18, 30);

List<FeatureModule> _bookingsFeatures(FeatureContext ctx) => <FeatureModule>[
  AuthFeature()..init(ctx),
  // The home greeting follows the clock, so it is pinned here: a golden must
  // not change because the suite ran in the morning instead of the evening.
  // 18:30 keeps the recorded reference (مساء الخير) exactly as it is.
  BookingCatalogFeature(clock: _fixedEvening)..init(ctx),
  BookingFlowFeature()..init(ctx),
  MyBookingsFeature()..init(ctx),
  BookingRemindersFeature()..init(ctx),
  BookingRatingFeature()..init(ctx),
  BookingSearchFeature()..init(ctx),
  BookingBranchesFeature()..init(ctx),
  BookingChatFeature()..init(ctx),
  ProfileFeature()..init(ctx),
];

({Widget app, List<FeatureModule> features}) _app(
  String template,
  List<FeatureModule> Function(FeatureContext) build,
) {
  GeneratedConfig.composedIds = const <String>[];
  final bus = EventBus();
  final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  final features = build(ctx);
  return (
    app: GeneratedApp(
      eventBus: bus,
      features: features,
      template: template,
      // The preset's own sample restaurant: the connector loads it from the
      // fakes, exactly as a preview build does.
      restaurantId: template == 'restaurant' ? GeneratedConfig.restaurantId : '',
      restaurantName: template == 'restaurant'
          ? GeneratedConfig.restaurantName
          : '',
    ),
    features: features,
  );
}

Future<void> _golden(
  WidgetTester tester,
  String template,
  List<FeatureModule> Function(FeatureContext) build,
  String name, {
  Future<void> Function(WidgetTester tester)? then,
}) async {
  final composed = _app(template, build);
  await pumpGolden(tester, composed.app);
  await signInGolden(tester, composed.features);
  if (then != null) await then(tester);
  await expectLater(
    find.byType(GeneratedApp),
    matchesGoldenFile('png/$name.png'),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder.first);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(loadGoldenFonts);

  testWidgets('restaurant: menu', (tester) async {
    await _golden(tester, 'restaurant', _restaurantFeatures, 'restaurant_menu');
  });

  testWidgets('restaurant: item detail', (tester) async {
    await _golden(
      tester,
      'restaurant',
      _restaurantFeatures,
      'restaurant_item',
      then: (tester) => _tap(tester, find.text('ميلك شيك لوتس')),
    );
  });

  testWidgets('bookings: home', (tester) async {
    await _golden(tester, 'bookings', _bookingsFeatures, 'bookings_home');
  });

  testWidgets('bookings: booking screen', (tester) async {
    await _golden(
      tester,
      'bookings',
      _bookingsFeatures,
      'bookings_search',
      then: (tester) => _tap(tester, find.text('حلاقة')),
    );
  });
}
