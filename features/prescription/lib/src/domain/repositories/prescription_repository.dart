import 'dart:typed_data';

import '../entities/prescription.dart';

/// The prescription routes, exactly as the backend contract names them:
/// the customer's own order number, and the app owner's order id.
abstract interface class PrescriptionRepository {
  /// `POST /api/v1/store-orders/{userId}/{number}/prescription`,
  /// `multipart/form-data` with one part called `file`.
  Future<PrescriptionState> upload(
    String userId,
    String number, {
    required List<int> bytes,
    required String filename,
    required String contentType,
  });

  /// `GET` the same route: the image bytes the customer uploaded.
  Future<Uint8List> customerImage(String userId, String number);

  /// `GET /api/v1/store-admin/{appId}/orders/{orderId}/prescription` with the
  /// platform token: the owner reads what the customer sent.
  Future<Uint8List> ownerImage(String appId, String orderId);
}
