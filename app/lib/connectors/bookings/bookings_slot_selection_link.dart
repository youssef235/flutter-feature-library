import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';

import '../bookings_part.dart';

/// Joins the catalog and the flow: اختار الموعد starts the flow over the bus
/// and opens the wizard.
final class BookingsSlotSelectionLink extends BookingsPart {
  const BookingsSlotSelectionLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingSlotSelectionRequested>().listen((event) {
      w.feature<BookingFlowFeature>()?.startFlow(
        serviceId: event.serviceId,
        packageName: event.packageName,
        specialistName: event.specialistName ?? 'أي أخصائي متاح',
        venueName: event.venueName,
        durationMin: event.durationMin,
        priceEgp: event.priceEgp,
      );
      w.navigator()?.pushNamed(BookingFlowFeature.homeRoute);
    });
  }
}
