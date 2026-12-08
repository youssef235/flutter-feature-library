import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Api implements ApiClient, MultipartApiClient {
  final calls = <String>[];
  Object? lastBody;
  ApiException? error;
  Map<String, dynamic> Function(String path)? onGet;

  Map<String, dynamic> _go(String call, [Object? body]) {
    calls.add(call);
    lastBody = body;
    final e = error;
    if (e != null) throw e;
    return {'id': 'x1', ...?(body as Map<String, dynamic>?)};
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    calls.add('GET $path');
    final e = error;
    if (e != null) throw e;
    return onGet!(path);
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('POST $path', body);

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('PUT $path', body);

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async => _go('PATCH $path', body);

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async => _go('DELETE $path');

  @override
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String field,
    required String filename,
    required List<int> bytes,
    required String contentType,
    Map<String, String>? fields,
  }) async {
    calls.add('MULTIPART $path $field $filename $contentType');
    return {'imageUrl': 'https://b/api/v1/media/m1', 'id': 'm1'};
  }
}

void main() {
  late _Api api;
  late SpringBootAdminRepository repo;

  setUp(() {
    api = _Api();
    repo = SpringBootAdminRepository(
      apiClient: api,
      collections: AdminConfig.defaultCollections,
      pageSize: 2,
    );
  });

  test('list walks every page of {items,page,size,total}', () async {
    api.onGet = (path) => path.contains('page=0')
        ? {
            'items': [
              {'id': 'a'},
              {'id': 'b'},
            ],
            'total': 3,
          }
        : {
            'items': [
              {'id': 'c'},
            ],
            'total': 3,
          };
    final r = await repo.list('app1', 'products');
    expect(r.map((e) => e.id), ['a', 'b', 'c']);
    expect(api.calls.first, 'GET admin/apps/app1/products?page=0&size=2');
  });

  test('create posts; update puts; read-only fields are never sent', () async {
    await repo.save(
      'app1',
      'products',
      const AdminRecord(
        values: {'name': 'n', 'rating': 4.5, 'soldCount': 9, 'updatedAt': 't'},
      ),
    );
    expect(api.calls.single, 'POST admin/apps/app1/products');
    expect(api.lastBody, {'name': 'n'});
    await repo.save(
      'app1',
      'products',
      const AdminRecord(
        id: 'p1',
        values: {
          'id': 'p1',
          'name': 'n',
          'sizes': ['42'],
          'discountPercent': 10,
        },
      ),
    );
    expect(api.calls.last, 'PUT admin/apps/app1/products/p1');
    expect(api.lastBody, {
      'name': 'n',
      'sizes': ['42'],
    });
  });

  test('delete calls DELETE', () async {
    await repo.delete('app1', 'products', 'p1');
    expect(api.calls.single, 'DELETE admin/apps/app1/products/p1');
  });

  test('403 and 401 become user-presentable messages', () async {
    api.error = const ApiException('x', statusCode: 403);
    await expectLater(
      repo.list('a', 'products'),
      throwsA(isA<AdminException>().having((e) => e.code, 'code', 'forbidden')),
    );
    api.error = const ApiException('x', statusCode: 401);
    await expectLater(
      repo.delete('a', 'products', 'p'),
      throwsA(
        isA<AdminException>().having((e) => e.code, 'code', 'unauthorized'),
      ),
    );
  });

  test('upload posts multipart field file and returns imageUrl', () async {
    final url = await repo.uploadImage(
      'app1',
      const AdminPickedImage(filename: 'a.PNG', bytes: [1]),
    );
    expect(url, 'https://b/api/v1/media/m1');
    expect(
      api.calls.single,
      'MULTIPART admin/apps/app1/media file a.PNG image/png',
    );
  });
}
