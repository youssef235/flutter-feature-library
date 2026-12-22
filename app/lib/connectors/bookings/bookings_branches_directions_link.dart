import 'dart:async';

import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bookings_part.dart';

/// The maps page for one branch: the pin when the branch has one, the typed
/// address otherwise. A search URL either way, so the maps app resolves it
/// without an API key.
Uri mapsUrlForAddress(String address, {double? lat, double? lon}) {
  final query = lat != null && lon != null
      ? '$lat,$lon'
      : Uri.encodeComponent(address.trim());
  return Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
}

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
      // The owner's address field can hold a services line instead of a
      // street; the pin on the branch is the place itself.
      if (address.isEmpty && !event.hasPin) return;
      final url = mapsUrlForAddress(address, lat: event.lat, lon: event.lon);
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
