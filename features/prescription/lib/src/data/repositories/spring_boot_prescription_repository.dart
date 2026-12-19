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

  /// The contract's own answers, in the customer's words. "Never uploaded"
  /// and "deleted" are the same answer: PRESCRIPTION_NOT_FOUND. There is no
  /// delete route, so nothing here builds one.
  PrescriptionException _failure(ApiException e) => switch (e.code) {
    'ORDER_NOT_FOUND' => const PrescriptionException(
      'ORDER_NOT_FOUND',
      'الطلب مش موجود. حدّث الصفحة وجرّب تاني.',
    ),
    'PRESCRIPTION_NOT_FOUND' => const PrescriptionException(
      'PRESCRIPTION_NOT_FOUND',
      'مفيش روشتة على الطلب ده.',
    ),
    'FORBIDDEN' => const PrescriptionException(
      'FORBIDDEN',
      'الطلب ده مش بتاعك.',
    ),
    'NOT_APP_OWNER' => const PrescriptionException(
      'NOT_APP_OWNER',
      'مش مسموح لك تشوف الطلبات دي.',
    ),
    'WRONG_TOKEN_TYPE' => const PrescriptionException(
      'WRONG_TOKEN_TYPE',
      'الجلسة دي مش مناسبة للطلب ده. سجّل دخول تاني.',
    ),
    'IMAGE_NOT_ALLOWED' => const PrescriptionException(
      'IMAGE_NOT_ALLOWED',
      'الملف لازم يكون صورة (JPG أو PNG أو GIF أو WEBP أو HEIC)، وأقل من ١٠ ميجا.',
    ),
    'PAYLOAD_TOO_LARGE' => const PrescriptionException(
      'PAYLOAD_TOO_LARGE',
      'الصورة كبيرة على الرفع. صوّرها بجودة أقل وجرّب تاني.',
    ),
    'INVALID_INPUT' => const PrescriptionException(
      'INVALID_INPUT',
      'الطلب ناقص حاجة. حدّث الصفحة وجرّب تاني.',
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
