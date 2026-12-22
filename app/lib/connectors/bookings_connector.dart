import 'bookings/bookings_branches_book_link.dart';
import 'bookings/bookings_branches_directions_link.dart';
import 'bookings/bookings_branches_part.dart';
import 'bookings/bookings_catalog_part.dart';
import 'bookings/bookings_chat_part.dart';
import 'bookings/bookings_flow_my_bookings_link.dart';
import 'bookings/bookings_flow_part.dart';
import 'bookings/bookings_flow_payment_link.dart';
import 'bookings/bookings_payment_my_bookings_link.dart';
import 'bookings/bookings_my_bookings_part.dart';
import 'bookings/bookings_nav_my_bookings_link.dart';
import 'bookings/bookings_nav_search_link.dart';
import 'bookings/bookings_rate_link.dart';
import 'bookings/bookings_rating_part.dart';
import 'bookings/bookings_reminders_link.dart';
import 'bookings/bookings_reminders_part.dart';
import 'bookings/bookings_slot_selection_link.dart';
import 'bookings_part.dart';

/// Host wiring for the bookings template's features, every part mounted.
///
/// Rule 11: booking features never import each other, so the host maps their
/// events onto each other's incoming contracts. The mapping lives in the
/// parts under `bookings/`; this class is the full set of them. A build that
/// composes only some booking features uses [ComposedBookingsConnector] with
/// the parts those features need (tools/compose.dart), so this file, and with
/// it every booking package, is imported only when all the parts are
/// composed. Every partner is optional: a missing feature's part is skipped
/// and nothing throws.
final class BookingsConnector extends ComposedBookingsConnector {
  BookingsConnector({
    required super.eventBus,
    required super.features,
    required super.sessionUserId,
    required super.navigator,
  }) : super(
         parts: const [
           BookingsCatalogPart(),
           BookingsBranchesPart(),
           BookingsBranchesDirectionsLink(),
           BookingsBranchesBookLink(),
           BookingsChatPart(),
           BookingsRemindersPart(),
           BookingsMyBookingsPart(),
           BookingsFlowPart(),
           BookingsRatingPart(),
           BookingsRemindersLink(),
           BookingsFlowMyBookingsLink(),
           BookingsFlowPaymentLink(),
           BookingsPaymentMyBookingsLink(),
           BookingsSlotSelectionLink(),
           BookingsRateLink(),
           BookingsNavMyBookingsLink(),
           BookingsNavSearchLink(),
         ],
       );
}
