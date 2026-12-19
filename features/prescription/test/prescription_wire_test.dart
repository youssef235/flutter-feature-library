import 'dart:typed_data';

import 'package:app_core/app_core.dart';
import 'package:feature_prescription/src/data/repositories/spring_boot_prescription_repository.dart';
import 'package:feature_prescription/src/domain/entities/prescription.dart';
import 'package:flutter_test/flutter_test.dart';

/// A client that records what was sent and answers whatever the test sets.
final class _Recorder implements ApiClient, MultipartApiClient, BinaryApiClient {
  String? path;
  String? field;
  String? filename;
  String? contentType;
  Map<String, dynamic> reply = const {'number': 'SO-1043', 'hasPrescription': true};
  ApiException? fail;
  Uint8List bytes = Uint8List.fromList([1, 2, 3]);

  @override
  Future<Map<String, dynamic>> getJson(String path, {Map<String, String>? headers}) async => reply;

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? body, Map<String, String>? headers}) async => reply;

  @override
  Future<Map<String, dynamic>> putJson(String path, {Object? body, Map<String, String>? headers}) async => reply;

  @override
  Future<Map<String, dynamic>> patchJson(String path, {Object? body, Map<String, String>? headers}) async => reply;

  @override
  Future<Map<String, dynamic>> deleteJson(String path, {Map<String, String>? headers}) async => reply;

  @override
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String field,
    required String filename,
    required List<int> bytes,
    required String contentType,
    Map<String, String>? fields,
  }) async {
    this.path = path;
    this.field = field;
    this.filename = filename;
    this.contentType = contentType;
    final e = fail;
    if (e != null) throw e;
    return reply;
  }

  @override
  Future<Uint8List> getBytes(String path, {Map<String, String>? headers}) async {
    this.path = path;
    final e = fail;
    if (e != null) throw e;
    return bytes;
  }
}

void main() {
  late _Recorder api;
  late SpringBootPrescriptionRepository repo;

  setUp(() {
    api = _Recorder();
    repo = SpringBootPrescriptionRepository(apiClient: api);
  });

  test('the customer uploads one part called file, on their own order', () async {
    final state = await repo.upload(
      'u1',
      'SO-1043',
      bytes: const [1, 2, 3],
      filename: 'script.jpg',
      contentType: 'image/jpeg',
    );
    expect(api.path, 'store-orders/u1/SO-1043/prescription');
    expect(api.field, 'file');
    expect(api.filename, 'script.jpg');
    expect(api.contentType, 'image/jpeg');
    expect(state.hasPrescription, isTrue);
    expect(state.number, 'SO-1043');
  });

  test('both readers take the same routes the contract names', () async {
    expect(await repo.customerImage('u1', 'SO-1043'), [1, 2, 3]);
    expect(api.path, 'store-orders/u1/SO-1043/prescription');
    await repo.ownerImage('app-1', 'o-9');
    expect(api.path, 'store-admin/app-1/orders/o-9/prescription');
  });

  test('an id with a slash is encoded, never a second path segment', () async {
    await repo.ownerImage('app-1', 'u1:7');
    expect(api.path, 'store-admin/app-1/orders/u1%3A7/prescription');
  });

  test('the server\'s refusals say what happened', () async {
    Future<String> codeFor(ApiException e) async {
      api.fail = e;
      try {
        await repo.upload('u1', 'SO-1', bytes: const [], filename: 'a.jpg', contentType: 'image/jpeg');
      } on PrescriptionException catch (x) {
        return x.code;
      }
      return 'none';
    }

    expect(
      await codeFor(const ApiException('forbidden', statusCode: 403, code: 'FORBIDDEN')),
      'FORBIDDEN',
    );
    expect(
      await codeFor(
        const ApiException(
          'no prescription',
          statusCode: 404,
          code: 'PRESCRIPTION_NOT_FOUND',
        ),
      ),
      'PRESCRIPTION_NOT_FOUND',
    );
    expect(
      await codeFor(
        const ApiException('no order', statusCode: 404, code: 'ORDER_NOT_FOUND'),
      ),
      'ORDER_NOT_FOUND',
    );
    expect(
      await codeFor(const ApiException('bad file', statusCode: 422, code: 'IMAGE_NOT_ALLOWED')),
      'IMAGE_NOT_ALLOWED',
    );
    expect(
      await codeFor(const ApiException('big', statusCode: 413, code: 'PAYLOAD_TOO_LARGE')),
      'PAYLOAD_TOO_LARGE',
    );
    expect(
      await codeFor(const ApiException('not owner', statusCode: 403, code: 'NOT_APP_OWNER')),
      'NOT_APP_OWNER',
    );
    expect(
      await codeFor(const ApiException('token', statusCode: 403, code: 'WRONG_TOKEN_TYPE')),
      'WRONG_TOKEN_TYPE',
    );
    expect(
      await codeFor(const ApiException('bad', statusCode: 400, code: 'INVALID_INPUT')),
      'INVALID_INPUT',
    );
    // The contract has no deleted state: it answers PRESCRIPTION_NOT_FOUND.
    expect(
      await codeFor(
        const ApiException('gone', statusCode: 404, code: 'PRESCRIPTION_NOT_FOUND'),
      ),
      'PRESCRIPTION_NOT_FOUND',
    );
  });
}
