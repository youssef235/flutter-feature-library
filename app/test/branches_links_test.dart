import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/bookings/bookings_branches_book_link.dart';
import 'package:banna_app/connectors/bookings/bookings_branches_directions_link.dart';
import 'package:banna_app/connectors/bookings_part.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The branches screen's two buttons used to reach nobody: it emitted
/// BookingBranchBookRequested / BookingBranchDirectionsRequested and no host
/// part listened. These tests pin the wiring that makes the taps do something.
void main() {
  test('the maps URL carries the address the owner typed', () {
    final url = mapsUrlForAddress(' ١٢ شارع التحرير، الدقي ');
    expect(url.host, 'www.google.com');
    expect(url.path, '/maps/search/');
    expect(url.queryParameters['api'], '1');
    expect(url.queryParameters['query'], '١٢ شارع التحرير، الدقي');
  });

  testWidgets('«احجز في الفرع ده» opens the search on the branch name', (
    tester,
  ) async {
    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final search = BookingSearchFeature()
      ..init(FeatureContext(eventBus: eventBus, storage: InMemoryKeyValueStore()));
    final branches = BookingBranchesFeature()
      ..init(FeatureContext(eventBus: eventBus, storage: InMemoryKeyValueStore()));

    final navigatorKey = GlobalKey<NavigatorState>();
    final wiring = BookingsWiring(
      eventBus: eventBus,
      features: [search, branches],
      sessionUserId: () => 'guest-user',
      navigator: () => navigatorKey.currentState,
    );
    const BookingsBranchesBookLink().mount(wiring);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: const Scaffold(body: Text('الفروع')),
        routes: {
          BookingSearchFeature.homeRoute: (_) =>
              const Scaffold(body: Text('البحث')),
        },
      ),
    );

    eventBus.emit(
      const BookingBranchBookRequested(
        branchId: 'br-1',
        branchName: 'صالون إليجانس',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('البحث'), findsOneWidget);
    expect(search.cubit.state.query, 'صالون إليجانس');
  });
}
