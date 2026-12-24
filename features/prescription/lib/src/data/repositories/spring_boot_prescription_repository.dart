import 'dart:typed_data';

import 'package:app_core/app_core.dart';

import '../../domain/entities/prescription.dart';
import '../../domain/repositories/prescription_repository.dart';
import '../../prescription_strings.dart';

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
    throw PrescriptionException(
      'NO_UPLOAD',
      PrescriptionStrings.forAppLanguage.uploadUnavailable,
    );
  }

  BinaryApiClient get _reader {
    final api = _api;
    if (api is BinaryApiClient) return api as BinaryApiClient;
    throw PrescriptionException(
      'NO_READ',
      PrescriptionStrings.forAppLanguage.readUnavailable,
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
  PrescriptionException _failure(ApiException e) {
    final s = PrescriptionStrings.forAppLanguage;
    return switch (e.code) {
      'ORDER_NOT_FOUND' => PrescriptionException(
        'ORDER_NOT_FOUND',
        s.orderMissing,
      ),
      'PRESCRIPTION_NOT_FOUND' => PrescriptionException(
        'PRESCRIPTION_NOT_FOUND',
        s.noPrescription,
      ),
      'FORBIDDEN' => PrescriptionException('FORBIDDEN', s.notYourOrder),
      'NOT_APP_OWNER' => PrescriptionException('NOT_APP_OWNER', s.notAllowed),
      'WRONG_TOKEN_TYPE' => PrescriptionException(
        'WRONG_TOKEN_TYPE',
        s.sessionMismatch,
      ),
      'IMAGE_NOT_ALLOWED' => PrescriptionException(
        'IMAGE_NOT_ALLOWED',
        s.badFile,
      ),
      'PAYLOAD_TOO_LARGE' => PrescriptionException(
        'PAYLOAD_TOO_LARGE',
        s.fileTooBig,
      ),
      'INVALID_INPUT' => PrescriptionException(
        'INVALID_INPUT',
        s.orderIncomplete,
      ),
      _ => PrescriptionException(e.code ?? 'SERVER', s.generic),
    };
  }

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
