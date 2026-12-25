import 'package:app_core/app_core.dart';

import '../../admin_strings.dart';
import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';

/// Admin content against the platform backend:
/// `/api/v1/admin/apps/{appId}/{collection}` (list `{items,page,size,total}`,
/// POST 201, PUT replaces the editable fields, DELETE 204) and
/// `.../media` for multipart image upload. Same bearer token as the rest
/// of the API; the host's client carries it.
final class SpringBootAdminRepository implements AdminRepository {
  const SpringBootAdminRepository({
    required ApiClient apiClient,
    this.collections = const [],
    this.pageSize = 100,
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;

  /// Used to find each collection's read-only keys before a write.
  final List<AdminCollection> collections;
  final int pageSize;

  static const _neverSent = {'id', 'updatedAt'};

  String _base(String appId, String collectionId) =>
      'admin/apps/${Uri.encodeComponent(appId)}/$collectionId';

  AdminException _failure(ApiException e) => switch (e.statusCode) {
    401 => AdminException(
      'unauthorized',
      AdminStrings.forAppLanguage.signInFirst,
    ),
    403 => AdminException('forbidden', AdminStrings.forAppLanguage.notAllowed),
    404 => AdminException(
      'not_found',
      AdminStrings.forAppLanguage.itemNotFound,
    ),
    413 => AdminException(
      'too_large',
      AdminStrings.forAppLanguage.imageTooBigOneMb,
    ),
    _ => AdminException(e.code ?? 'server', e.message),
  };

  Set<String> _readOnly(String collectionId) => {
    ..._neverSent,
    for (final c in collections)
      if (c.id == collectionId) ...c.readOnlyKeys,
  };

  AdminRecord _record(Map<String, dynamic> json) =>
      AdminRecord(id: json['id'] as String?, values: Map.of(json));

  @override
  Future<List<AdminRecord>> list(String appId, String collectionId) async {
    try {
      final records = <AdminRecord>[];
      var page = 0;
      while (true) {
        final json = await _apiClient.getJson(
          '${_base(appId, collectionId)}?page=$page&size=$pageSize',
        );
        final items = (json['items'] as List<dynamic>? ?? const [])
            .map((e) => _record(e as Map<String, dynamic>))
            .toList(growable: false);
        records.addAll(items);
        final total = (json['total'] as num?)?.toInt() ?? records.length;
        if (items.isEmpty || records.length >= total) return records;
        page++;
      }
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<AdminRecord> save(
    String appId,
    String collectionId,
    AdminRecord record,
  ) async {
    final skip = _readOnly(collectionId);
    // Everything else is sent back, so nested lists this form does not
    // edit (sizes, services) are not wiped by the replacing PUT.
    final body = {
      for (final e in record.values.entries)
        if (!skip.contains(e.key)) e.key: e.value,
    };
    try {
      final id = record.id;
      final json = id == null
          ? await _apiClient.postJson(_base(appId, collectionId), body: body)
          : await _apiClient.putJson(
              '${_base(appId, collectionId)}/${Uri.encodeComponent(id)}',
              body: body,
            );
      return _record(json);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> delete(
    String appId,
    String collectionId,
    String recordId,
  ) async {
    try {
      await _apiClient.deleteJson(
        '${_base(appId, collectionId)}/${Uri.encodeComponent(recordId)}',
      );
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  static String _contentType(String filename) {
    final f = filename.toLowerCase();
    if (f.endsWith('.png')) return 'image/png';
    if (f.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Future<String> uploadImage(String appId, AdminPickedImage image) async {
    final api = _apiClient;
    final client = api is MultipartApiClient ? api as MultipartApiClient : null;
    if (client == null) {
      throw AdminException(
        'unsupported',
        AdminStrings.forAppLanguage.uploadUnavailable,
      );
    }
    try {
      final json = await client.postMultipart(
        'admin/apps/${Uri.encodeComponent(appId)}/media',
        field: 'file',
        filename: image.filename,
        bytes: image.bytes,
        contentType: _contentType(image.filename),
      );
      final url = json['imageUrl'] as String?;
      if (url == null) {
        throw AdminException('server', AdminStrings.forAppLanguage.uploadNoUrl);
      }
      return url;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
