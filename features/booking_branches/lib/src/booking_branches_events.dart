import 'package:app_core/app_core.dart';

/// Emitted on احجز في الفرع ده; the host starts the booking flow.
final class BookingBranchBookRequested extends AppEvent {
  const BookingBranchBookRequested({
    required this.branchId,
    required this.branchName,
  });

  final String branchId;
  final String branchName;
}

/// Emitted on الاتجاهات; the host opens the maps app.
///
/// The pin wins over the address: the address the owner types can be a
/// services line rather than a street, so a host that has [lat]/[lon] points
/// the map at the branch itself.
final class BookingBranchDirectionsRequested extends AppEvent {
  const BookingBranchDirectionsRequested({
    required this.branchId,
    required this.address,
    this.lat,
    this.lon,
  });

  final String branchId;
  final String address;
  final double? lat;
  final double? lon;

  bool get hasPin => lat != null && lon != null;
}
