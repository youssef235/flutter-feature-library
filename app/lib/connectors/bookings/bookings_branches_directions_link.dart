import 'dart:async';

import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bookings_part.dart';

/// The maps page for one branch address: a plain search URL, so the map app
/// resolves whatever the owner typed instead of a coordinate the screen
/// would have to invent.
Uri mapsUrlForAddress(String address) => Uri.parse(
  'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address.trim())}',
);

/// «الاتجاهات» on the branches screen hands the branch address to the maps
/// app. Without this the tap reached nobody: the screen emits
/// [BookingBranchDirectionsRequested] and no part listened, so the button did
/// nothing at all in the built app.
final class BookingsBranchesDirectionsLink extends BookingsPart {
  const BookingsBranchesDirectionsLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingBranchDirectionsRequested>().listen((event) {
      final address = event.address.trim();
      if (address.isEmpty) return;
      final url = mapsUrlForAddress(address);
      unawaited(() async {
        try {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } catch (_) {
          // No browser to hand the map to (a test, a shell without one):
          // the tap is not a crash.
        }
      }());
    });
  }
}
