import 'dart:async';

import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_search/feature_booking_search.dart';

import '../bookings_part.dart';

/// «احجز في الفرع ده» opens the search on that branch's own name, so the
/// customer lands on what the branch offers instead of on a tap that did
/// nothing. The branch carries no service of its own, so the host cannot
/// start the wizard straight from it; the search is the first step that can.
final class BookingsBranchesBookLink extends BookingsPart {
  const BookingsBranchesBookLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingBranchBookRequested>().listen((event) {
      final search = w.feature<BookingSearchFeature>();
      final navigator = w.navigator();
      if (search == null || navigator == null) return;
      navigator.pushNamed(BookingSearchFeature.homeRoute);
      final name = event.branchName.trim();
      if (name.isNotEmpty) unawaited(search.cubit.searchFor(name));
    });
  }
}
