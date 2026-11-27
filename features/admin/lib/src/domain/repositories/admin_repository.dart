import '../entities/admin_collection.dart';

/// Content management for one generated app. Content is scoped per app.
abstract interface class AdminRepository {
  Future<List<AdminRecord>> list(String appId, String collectionId);

  /// Creates the record when [AdminRecord.id] is null, else updates it.
  Future<AdminRecord> save(
    String appId,
    String collectionId,
    AdminRecord record,
  );

  Future<void> delete(String appId, String collectionId, String recordId);

  /// Uploads an image and returns its public URL.
  Future<String> uploadImage(String appId, AdminPickedImage image);
}

/// Domain failure; [message] is user-presentable.
final class AdminException implements Exception {
  const AdminException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'AdminException($code): $message';
}
