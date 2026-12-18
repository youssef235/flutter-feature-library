import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

/// The prescription upload goes to the order's own route as one multipart
/// file, and every refusal comes back as a [StoreOrdersException] the screen
/// can show instead of an endless spinner.
final class _UploadApi implements ApiClient, MultipartApiClient {
  _UploadApi({this.failure});

  final Object? failure;
  String? path;
  String? field;
  String? filename;
  String? contentType;
  List<int>? bytes;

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
    this.bytes = bytes;
    this.contentType = contentType;
    final f = failure;
    if (f != null) throw f;
    return <String, dynamic>{'number': 'SO-1001', 'hasPrescription': true};
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// An ApiClient that cannot upload at all (an older host app).
final class _NoUploadApi implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  final photo = <int>[0xFF, 0xD8, 0xFF, 0xE0, 0, 16, 0xFF, 0xD9];

  test('the photo goes to the order prescription route as one file part', () async {
    final api = _UploadApi();
    final repo = SpringBootStoreOrdersRepository(apiClient: api);

    await repo.attachPrescription('au_1', 'SO-1001',
        bytes: photo, contentType: 'image/jpeg');

    expect(api.path, 'store-orders/au_1/SO-1001/prescription');
    expect(api.field, 'file');
    expect(api.contentType, 'image/jpeg');
    expect(api.bytes, photo);
    expect(api.filename, isNotEmpty);
  });

  test('a refused image keeps the server message', () {
    const refused = ApiException(
      'The prescription must be an image.',
      statusCode: 422,
      code: 'IMAGE_NOT_ALLOWED',
    );
    final repo = SpringBootStoreOrdersRepository(apiClient: _UploadApi(failure: refused));

    expect(
      () => repo.attachPrescription('au_1', 'SO-1001',
          bytes: photo, contentType: 'image/jpeg'),
      throwsA(isA<StoreOrdersException>()
          .having((e) => e.code, 'code', 'invalid')
          .having((e) => e.message, 'message', refused.message)),
    );
  });

  test('an unknown order is a not_found failure', () {
    const missing = ApiException('This order does not exist.',
        statusCode: 404, code: 'ORDER_NOT_FOUND');
    final repo = SpringBootStoreOrdersRepository(apiClient: _UploadApi(failure: missing));

    expect(
      () => repo.attachPrescription('au_1', 'SO-0000',
          bytes: photo, contentType: 'image/jpeg'),
      throwsA(isA<StoreOrdersException>().having((e) => e.code, 'code', 'not_found')),
    );
  });

  test('a client that cannot upload says so instead of failing silently', () {
    final repo = SpringBootStoreOrdersRepository(apiClient: _NoUploadApi());

    expect(
      () => repo.attachPrescription('au_1', 'SO-1001',
          bytes: photo, contentType: 'image/jpeg'),
      throwsA(isA<StoreOrdersException>()
          .having((e) => e.code, 'code', 'upload_unsupported')),
    );
  });

  test('the detail carries whether a photo is attached', () {
    final detail = StoreOrderDetailDto.fromJson(<String, dynamic>{
      'number': 'SO-1001',
      'status': 'PREPARING',
      'hasPrescription': true,
    }).detail;

    expect(detail.hasPrescription, isTrue);
  });

  test('the fake repository remembers the upload', () async {
    final fake = FakeStoreOrdersRepository();
    expect(fake.hasPrescription('SO-2841'), isFalse);

    await fake.attachPrescription('u1', 'SO-2841',
        bytes: photo, contentType: 'image/jpeg');

    expect(fake.hasPrescription('SO-2841'), isTrue);
    expect((await fake.order('u1', 'SO-2841')).hasPrescription, isTrue);
  });
}
