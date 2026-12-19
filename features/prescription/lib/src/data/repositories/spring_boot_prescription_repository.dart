import 'dart:typed_data';

import 'package:app_core/app_core.dart';

import '../../domain/entities/prescription.dart';
import '../../domain/repositories/prescription_repository.dart';

/// The prescription routes against the platform backend (backend PR #40).
/// The token stays here: the image never reaches a URL, so the screen can
/// only show it through this repository.
final class SpringBootPrescriptionRepository implements PrescriptionRepository {
  SpringBootPrescriptionRepository({required ApiClient apiClient})
    : _api = apiClient;

  final ApiClient _api;

  MultipartApiClient get _uploader {
    final api = _api;
    if (api is MultipartApiClient) return api as MultipartApiClient;
    throw const PrescriptionException(
      'NO_UPLOAD',
      'الرفع مش متاح في النسخة دي من التطبيق.',
    );
  }

  BinaryApiClient get _reader {
    final api = _api;
    if (api is BinaryApiClient) return api as BinaryApiClient;
    throw const PrescriptionException(
      'NO_READ',
      'قراءة الروشتة مش متاحة في النسخة دي من التطبيق.',
    );
  }

  static String _customer(String userId, String number) =>
      'store-orders/${Uri.encodeComponent(userId)}/'
      '${Uri.encodeComponent(number)}/prescription';

  static String _owner(String appId, String orderId) =>
      'store-admin/${Uri.encodeComponent(appId)}/orders/'
      '${Uri.encodeComponent(orderId)}/prescription';

  PrescriptionException _failure(ApiException e) => switch (e.statusCode) {
    403 => const PrescriptionException('FORBIDDEN', 'الطلب ده مش بتاعك.'),
    404 when e.code == 'PRESCRIPTION_NOT_FOUND' => const PrescriptionException(
      'PRESCRIPTION_NOT_FOUND',
      'مفيش روشتة على الطلب ده.',
    ),
    // Sent and then removed: the order is fine, the image is gone, and that
    // is a different sentence from "never sent".
    404 when e.code == 'PRESCRIPTION_DELETED' => const PrescriptionException(
      'PRESCRIPTION_DELETED',
      'الروشتي اتشالت من الطلب. ارفع صورة تانية.',
    ),
    404 => const PrescriptionException(
      'ORDER_NOT_FOUND',
      'الطلب مش موجود. حدّث الصفحة وجرّب تاني.',
    ),
    422 => const PrescriptionException(
      'IMAGE_NOT_ALLOWED',
      'الملف لازم يكون صورة، وأقل من ١٠ ميجا.',
    ),
    _ => PrescriptionException(
      e.code ?? 'SERVER',
      'مش قادرين نكمّل دلوقتي. جرّب تاني.',
    ),
  };

  @override
  Future<PrescriptionState> upload(
    String userId,
    String number, {
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    try {
      final json = await _uploader.postMultipart(
        _customer(userId, number),
        field: 'file',
        filename: filename,
        bytes: bytes,
        contentType: contentType,
      );
      return PrescriptionState.fromJson(json);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<Uint8List> customerImage(String userId, String number) async {
    try {
      return await _reader.getBytes(_customer(userId, number));
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<Uint8List> ownerImage(String appId, String orderId) async {
    try {
      return await _reader.getBytes(_owner(appId, orderId));
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
