import 'dart:typed_data';

import '../../domain/entities/prescription.dart';
import '../../domain/repositories/prescription_repository.dart';

/// A repository that answers in memory, so the screen is testable and the
/// preview works without a server.
final class FakePrescriptionRepository implements PrescriptionRepository {
  FakePrescriptionRepository({this.hasPrescription = false});

  bool hasPrescription;
  Uint8List image = Uint8List.fromList([1, 2, 3]);
  PrescriptionException? failNext;
  final List<String> calls = [];

  @override
  Future<PrescriptionState> upload(
    String userId,
    String number, {
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    calls.add('upload:$number');
    final e = failNext;
    if (e != null) {
      failNext = null;
      throw e;
    }
    hasPrescription = true;
    return PrescriptionState(number: number, hasPrescription: true);
  }

  @override
  Future<Uint8List> customerImage(String userId, String number) async {
    calls.add('customerImage:$number');
    if (!hasPrescription) {
      throw const PrescriptionException(
        'PRESCRIPTION_NOT_FOUND',
        'لا توجد روشتة على هذا الطلب.',
      );
    }
    return image;
  }

  @override
  Future<Uint8List> ownerImage(String appId, String orderId) async {
    calls.add('ownerImage:$orderId');
    return image;
  }
}
