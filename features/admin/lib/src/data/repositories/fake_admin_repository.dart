import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';

/// In-memory admin repository for tests and offline use. Starts empty:
/// it holds only what the caller saved.
final class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({this.failNext = false});

  /// Makes the next call throw once, to exercise error states.
  bool failNext;

  final Map<String, List<AdminRecord>> _data = {};
  int _nextId = 1;

  void _maybeFail() {
    if (failNext) {
      failNext = false;
      throw const AdminException('server', 'تعذّر الاتصال بالسيرفر.');
    }
  }

  List<AdminRecord> _bucket(String appId, String collectionId) =>
      _data.putIfAbsent('$appId/$collectionId', () => []);

  @override
  Future<List<AdminRecord>> list(String appId, String collectionId) async {
    _maybeFail();
    return List.of(_bucket(appId, collectionId));
  }

  @override
  Future<AdminRecord> save(
    String appId,
    String collectionId,
    AdminRecord record,
  ) async {
    _maybeFail();
    final bucket = _bucket(appId, collectionId);
    if (record.id == null) {
      final created = AdminRecord(
        id: 'rec-${_nextId++}',
        values: record.values,
      );
      bucket.add(created);
      return created;
    }
    final i = bucket.indexWhere((r) => r.id == record.id);
    if (i < 0) throw const AdminException('not_found', 'العنصر غير موجود');
    bucket[i] = record;
    return record;
  }

  @override
  Future<void> delete(
    String appId,
    String collectionId,
    String recordId,
  ) async {
    _maybeFail();
    _bucket(appId, collectionId).removeWhere((r) => r.id == recordId);
  }

  @override
  Future<String> uploadImage(String appId, AdminPickedImage image) async {
    _maybeFail();
    return 'https://uploads.invalid/$appId/${image.filename}';
  }
}
