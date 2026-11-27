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
final class BookingBranchDirectionsRequested extends AppEvent {
  const BookingBranchDirectionsRequested({
    required this.branchId,
    required this.address,
  });

  final String branchId;
  final String address;
}
